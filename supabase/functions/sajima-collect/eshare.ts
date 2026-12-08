// 공유누리 OPEN API 클라이언트 (공식 가이드 v2.2, docs/공유누리_API_가이드_v2.2.pdf)
// 인증키가 URL 경로에 들어가므로, 오류 메시지·로그에는 URL을 절대 넣지 않는다.
import type { Raw } from "./normalize.ts";

const BASE = "https://www.eshare.go.kr/eshare-openapi";
export const GOODS_CLASS = "020000"; // 물품(대여)
export const LIST_PAGE_SIZE = 1000; // 가이드상 최대
export const DETAIL_BATCH = 100; // 가이드상 최대

export class EshareError extends Error {
  readonly status: number | null;
  constructor(message: string, status: number | null) {
    super(message);
    this.status = status;
  }
}

export interface EshareClientOptions {
  key: string;
  fetchImpl?: typeof fetch;
  retries?: number;
  timeoutMs?: number;
  sleep?: (ms: number) => Promise<void>;
}

export class EshareClient {
  private readonly key: string;
  private readonly fetchImpl: typeof fetch;
  private readonly retries: number;
  private readonly timeoutMs: number;
  private readonly sleep: (ms: number) => Promise<void>;

  constructor(o: EshareClientOptions) {
    if (!o.key || !/^[A-Za-z0-9_\-=+/.]+$/.test(o.key)) {
      throw new EshareError("invalid api key format", null);
    }
    this.key = o.key;
    this.fetchImpl = o.fetchImpl ?? fetch;
    this.retries = o.retries ?? 3;
    this.timeoutMs = o.timeoutMs ?? 30_000;
    this.sleep = o.sleep ?? ((ms) => new Promise((r) => setTimeout(r, ms)));
  }

  /** label 은 로그용 이름 (예: "list p3"). URL 대신 이것만 기록한다. */
  private async call(path: string, body: unknown, label: string): Promise<Raw> {
    const url = `${BASE}/${path}/${encodeURIComponent(this.key)}`;
    let last: EshareError | null = null;
    for (let attempt = 0; attempt <= this.retries; attempt++) {
      if (attempt > 0) await this.sleep(500 * 2 ** (attempt - 1));
      const ctrl = new AbortController();
      const timer = setTimeout(() => ctrl.abort(), this.timeoutMs);
      try {
        const res = await this.fetchImpl(url, {
          method: "POST",
          headers: { "Content-Type": "application/json", Accept: "application/json" },
          body: JSON.stringify(body),
          signal: ctrl.signal,
        });
        const text = await res.text();
        if (res.status === 401 || res.status === 403) {
          // 키 문제는 재시도해도 소용없다
          throw new EshareError(`${label}: HTTP ${res.status} (인증키 확인 필요)`, res.status);
        }
        if (!res.ok) {
          last = new EshareError(`${label}: HTTP ${res.status}`, res.status);
          continue;
        }
        let json: Raw;
        try {
          json = JSON.parse(text);
        } catch {
          last = new EshareError(`${label}: JSON 아님`, res.status);
          continue;
        }
        return json;
      } catch (e) {
        if (e instanceof EshareError && (e.status === 401 || e.status === 403)) throw e;
        last = e instanceof EshareError
          ? e
          : new EshareError(`${label}: ${(e as Error)?.name === "AbortError" ? "timeout" : "network error"}`, null);
      } finally {
        clearTimeout(timer);
      }
    }
    throw last ?? new EshareError(`${label}: failed`, null);
  }

  static rows(json: Raw): Raw[] {
    const d = json.data;
    if (Array.isArray(d)) return d as Raw[];
    if (d && typeof d === "object" && Array.isArray((d as Raw).list)) return (d as Raw).list as Raw[];
    return [];
  }

  async listPage(pageNo: number, opts: { updBgngYmd?: string; updEndYmd?: string } = {}): Promise<Raw[]> {
    const body: Raw = { pageNo, numOfRows: LIST_PAGE_SIZE, ...opts };
    const json = await this.call(`rsrc/list/${GOODS_CLASS}`, body, `list p${pageNo}`);
    return EshareClient.rows(json);
  }

  /** 목록 전체. 한 페이지라도 실패하면 예외 → 호출 측은 삭제 처리를 건너뛴다. */
  async listAll(opts: { updBgngYmd?: string; updEndYmd?: string } = {}, maxPages = 40): Promise<Raw[]> {
    const all: Raw[] = [];
    for (let p = 1; p <= maxPages; p++) {
      const rows = await this.listPage(p, opts);
      all.push(...rows);
      if (rows.length < LIST_PAGE_SIZE) return all;
    }
    throw new EshareError(`list: ${maxPages}페이지를 넘음 (중단)`, null);
  }

  async details(rsrcNos: string[]): Promise<Raw[]> {
    if (rsrcNos.length === 0) return [];
    if (rsrcNos.length > DETAIL_BATCH) throw new EshareError("detail: 100건 초과", null);
    const json = await this.call("rsrc/detail", { rsrcNoList: rsrcNos }, `detail x${rsrcNos.length}`);
    return EshareClient.rows(json);
  }
}
