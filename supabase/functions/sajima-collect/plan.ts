// 목록 단계 계획: 목록 한 페이지 → DB 에 보낼 (id, 지문)과 새 행 후보.
// 비교(바뀜·오래됨·사라짐)는 DB 함수(0004)가 한다. 입출력이 없는 순수 함수라 단위 테스트로 검증한다.
import { listFingerprint, rowFromList } from "./normalize.ts";
import type { ItemRow, Raw } from "./normalize.ts";

export interface PageEntry {
  id: string;
  fp: string;
  /** 테이블에 없을 때 넣을 임시 행 (상세를 받기 전) */
  row: ItemRow;
}

export interface PagePlan {
  entries: PageEntry[];
  skippedInvalid: number;
}

export const DETAIL_REFRESH_DAYS = 7;
/** 이번 순회에서 본 건수가 활성 건수의 이 비율보다 적으면 API 이상으로 보고 삭제 처리를 하지 않는다. */
export const MIN_LIST_RATIO = 0.7;

export function planPage(listed: Raw[]): PagePlan {
  const entries: PageEntry[] = [];
  const seen = new Set<string>();
  let skippedInvalid = 0;
  for (const r of listed) {
    const row = rowFromList(r);
    if (!row) {
      skippedInvalid++;
      continue;
    }
    const id = row.source_resource_id;
    if (seen.has(id)) continue; // 중복 제거
    seen.add(id);
    entries.push({ id, fp: listFingerprint(r), row });
  }
  return { entries, skippedInvalid };
}

export function chunk<T>(arr: T[], size: number): T[][] {
  const out: T[][] = [];
  for (let i = 0; i < arr.length; i += size) out.push(arr.slice(i, i + size));
  return out;
}

/** 동시 실행 수를 제한해 순서대로 처리 */
export async function pool<T, R>(items: T[], limit: number, fn: (t: T) => Promise<R>): Promise<R[]> {
  const out: R[] = new Array(items.length);
  let next = 0;
  const workers = Array.from({ length: Math.min(limit, items.length) }, async () => {
    while (true) {
      const i = next++;
      if (i >= items.length) return;
      out[i] = await fn(items[i]);
    }
  });
  await Promise.all(workers);
  return out;
}
