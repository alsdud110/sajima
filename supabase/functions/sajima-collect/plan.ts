// 목록 단계 계획: DB 현황 + 이번 목록 → 무엇을 넣고/표시하고/비활성화할지.
// 입출력이 없는 순수 함수라 단위 테스트로 검증한다.
import { listFingerprint, rowFromList } from "./normalize.ts";
import type { ItemRow, Raw } from "./normalize.ts";

export interface ExistingItem {
  source_resource_id: string;
  list_fingerprint: string | null;
  detail_synced_at: string | null;
  is_active: boolean;
}

export interface ListPlan {
  /** 새 자원: 목록 값으로 만든 임시 행 (detail_pending=true) */
  inserts: Array<ItemRow & { list_fingerprint: string; detail_pending: true }>;
  /** 기존 자원 중 목록 지문이 바뀌었거나 오래돼 상세를 다시 받을 것 */
  markPending: Array<{ id: string; fingerprint: string }>;
  /** 이번 목록에서 보인 기존 자원 (last_seen_at 갱신, 재활성화) */
  seen: string[];
  /** 비활성화할 자원 (목록에서 사라짐) — safe 가 false 면 비움 */
  deactivate: string[];
  /** 삭제 처리를 해도 안전한지 (목록이 비정상적으로 줄지 않았는지) */
  safe: boolean;
  skippedInvalid: number;
}

export const DETAIL_REFRESH_DAYS = 7;
/** 이번 목록이 기존 활성 건수의 이 비율보다 적으면 API 이상으로 보고 삭제 처리를 하지 않는다. */
export const MIN_LIST_RATIO = 0.7;

export function planList(
  existing: ExistingItem[],
  listed: Raw[],
  changedIds: Set<string>,
  now: Date,
): ListPlan {
  const byId = new Map(existing.map((e) => [e.source_resource_id, e]));
  const staleBefore = now.getTime() - DETAIL_REFRESH_DAYS * 86_400_000;

  const inserts: ListPlan["inserts"] = [];
  const markPending: ListPlan["markPending"] = [];
  const seenSet = new Set<string>();
  let skippedInvalid = 0;

  for (const r of listed) {
    const row = rowFromList(r);
    if (!row) {
      skippedInvalid++;
      continue;
    }
    const id = row.source_resource_id;
    if (seenSet.has(id)) continue; // 중복 제거
    seenSet.add(id);
    const fp = listFingerprint(r);
    const ex = byId.get(id);
    if (!ex) {
      inserts.push({ ...row, list_fingerprint: fp, detail_pending: true });
      continue;
    }
    const synced = ex.detail_synced_at ? Date.parse(ex.detail_synced_at) : NaN;
    const stale = Number.isNaN(synced) || synced < staleBefore;
    if (ex.list_fingerprint !== fp || stale || changedIds.has(id) || !ex.is_active) {
      markPending.push({ id, fingerprint: fp });
    }
  }

  const activeBefore = existing.filter((e) => e.is_active).length;
  const safe = seenSet.size > 0 && (activeBefore === 0 || seenSet.size >= activeBefore * MIN_LIST_RATIO);
  const deactivate = safe
    ? existing.filter((e) => e.is_active && !seenSet.has(e.source_resource_id)).map((e) => e.source_resource_id)
    : [];

  return {
    inserts,
    markPending,
    seen: [...seenSet].filter((id) => byId.has(id)),
    deactivate,
    safe,
    skippedInvalid,
  };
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
