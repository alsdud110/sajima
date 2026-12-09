// 사지마 수집 Edge Function `sajima-collect` (Deno). nagado 프로젝트에 함께 배포 — nagado 의 `collect` 와 별개.
// pg_cron 이 1분마다 호출한다. 호출당 CPU 한도가 짧아 한 번에 조금씩만 한다 (0004).
//   - 목록 순회 중이면: 목록 1페이지(1,000건) 처리. 순회는 하루 1회(LIST_INTERVAL_H).
//   - 아니면: 대기 중인 상세 최대 300건.
//   - 할 일이 없으면 기록 없이 바로 끝난다.
// 비밀값(Edge Function Secrets): SAJIMA_ESHARE_API_KEY, SAJIMA_COLLECT_SECRET (nagado 비밀값과 구분)
// 자동 제공: SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY
// Verify JWT 는 끄고, 헤더 x-collect-secret 로 막는다.
import { createClient } from "npm:@supabase/supabase-js@2";
import type { SupabaseClient } from "npm:@supabase/supabase-js@2";
import { DETAIL_BATCH, EshareClient, EshareError, LIST_PAGE_SIZE } from "./eshare.ts";
import { rowFromDetail } from "./normalize.ts";
import { chunk, DETAIL_REFRESH_DAYS, MIN_LIST_RATIO, planPage, pool } from "./plan.ts";

const LIST_INTERVAL_H = 20;
const LIST_LEASE_S = 90;
const DETAIL_BATCHES_PER_RUN = 3;
const CONCURRENCY = 3;

function timingSafeEqual(a: string, b: string): boolean {
  const ea = new TextEncoder().encode(a);
  const eb = new TextEncoder().encode(b);
  let diff = ea.length ^ eb.length;
  for (let i = 0; i < Math.max(ea.length, eb.length); i++) diff |= (ea[i] ?? 0) ^ (eb[i] ?? 0);
  return diff === 0;
}

function ymdKst(d: Date): string {
  const k = new Date(d.getTime() + 9 * 3_600_000);
  return k.toISOString().slice(0, 10).replace(/-/g, "");
}

const json = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), { status, headers: { "Content-Type": "application/json" } });

const isAuthError = (e: unknown) => e instanceof EshareError && (e.status === 401 || e.status === 403);

interface ListSlot {
  o_cycle: string;
  o_page: number;
  o_new: boolean;
}

interface RunState {
  counts: Record<string, number>;
  errors: string[];
  listOk: boolean;
}

async function listStep(db: SupabaseClient, client: EshareClient, slot: ListSlot, st: RunState) {
  const startedAt = new Date();
  st.counts.list_page = slot.o_page;
  try {
    if (slot.o_new) {
      // 수정일 증분 조회: 목록 값이 같아도 상세가 바뀐 자원을 찾는다 (실패해도 진행)
      try {
        const since = ymdKst(new Date(startedAt.getTime() - 2 * 86_400_000));
        const changed = await client.listAll({ updBgngYmd: since, updEndYmd: ymdKst(startedAt) }, 5);
        const ids = changed.map((r) => r.rsrcNo).filter((v): v is string => typeof v === "string");
        let marked = 0;
        for (const part of chunk(ids, 500)) {
          const { data, error } = await db.rpc("sajima_collect_mark_pending", { p_ids: part });
          if (error) throw new Error(error.message);
          marked += (data as number) ?? 0;
        }
        st.counts.changed = ids.length;
        st.counts.changed_marked = marked;
      } catch (e) {
        if (isAuthError(e)) throw e;
        st.errors.push(`incremental: ${(e as Error).message}`);
      }
    }

    const listed = await client.listPage(slot.o_page);
    const plan = planPage(listed);
    st.counts.listed = listed.length;
    st.counts.skipped_invalid = plan.skippedInvalid;

    const staleBefore = new Date(startedAt.getTime() - DETAIL_REFRESH_DAYS * 86_400_000).toISOString();
    const { data: missing, error: seenErr } = await db.rpc("sajima_collect_seen_page", {
      p_items: plan.entries.map((e) => ({ id: e.id, fp: e.fp })),
      p_stale_before: staleBefore,
    });
    if (seenErr) throw new Error(`seen: ${seenErr.message}`);

    const missingSet = new Set((missing as string[] | null) ?? []);
    const now = new Date().toISOString();
    const inserts = plan.entries
      .filter((e) => missingSet.has(e.id))
      .map((e) => ({ ...e.row, list_fingerprint: e.fp, detail_pending: true, last_seen_at: now, synced_at: now }));
    for (const part of chunk(inserts, 500)) {
      const { error } = await db.from("sajima_items")
        .upsert(part, { onConflict: "source_resource_id", ignoreDuplicates: true });
      if (error) throw new Error(`insert: ${error.message}`);
    }
    st.counts.inserted = inserts.length;

    if (listed.length < LIST_PAGE_SIZE) {
      const { data: fin, error: finErr } = await db.rpc("sajima_collect_finish_list", {
        p_cycle: slot.o_cycle,
        p_min_ratio: MIN_LIST_RATIO,
      });
      if (finErr) throw new Error(`finish: ${finErr.message}`);
      const f = fin as { ok: boolean; safe?: boolean; seen?: number; deactivated?: number };
      st.counts.seen = f.seen ?? 0;
      st.counts.deactivated = f.deactivated ?? 0;
      if (f.ok && f.safe === false) st.errors.push(`list: 건수가 비정상적으로 적어 삭제 처리 생략 (${f.seen}건)`);
      st.listOk = f.ok;
    } else {
      await db.rpc("sajima_collect_end_list_page", { p_cycle: slot.o_cycle, p_abort: false });
    }
  } catch (e) {
    // 한 페이지라도 놓치면 삭제 처리가 틀어지므로 순회를 버리고 다음 호출에서 처음부터 다시 한다
    await db.rpc("sajima_collect_end_list_page", { p_cycle: slot.o_cycle, p_abort: true });
    if (isAuthError(e)) throw e;
    st.errors.push((e as Error).message);
  }
}

async function detailStep(db: SupabaseClient, client: EshareClient, st: RunState) {
  const { data: pending, error: pendErr } = await db.from("sajima_items")
    .select("source_resource_id").eq("detail_pending", true)
    .order("detail_fail_count").order("source_resource_id")
    .limit(DETAIL_BATCHES_PER_RUN * DETAIL_BATCH);
  if (pendErr) throw new Error(`pending: ${pendErr.message}`);
  const ids = (pending ?? []).map((p) => p.source_resource_id as string);
  st.counts.detail_requested = ids.length;
  st.counts.detail_saved = 0;

  await pool(chunk(ids, DETAIL_BATCH), CONCURRENCY, async (batch) => {
    try {
      const raw = await client.details(batch);
      const now = new Date().toISOString();
      const rows = raw.map(rowFromDetail).filter((r) => r !== null);
      const got = new Set(rows.map((r) => r!.source_resource_id));
      if (rows.length) {
        const { error } = await db.from("sajima_items").upsert(
          rows.map((r) => ({
            ...r,
            detail_pending: false,
            detail_synced_at: now,
            detail_fail_count: 0,
            synced_at: now,
          })),
          { onConflict: "source_resource_id" },
        );
        if (error) throw new Error(`detail upsert: ${error.message}`);
        st.counts.detail_saved += rows.length;
      }
      const missing = batch.filter((id) => !got.has(id));
      if (missing.length) {
        await db.rpc("sajima_collect_detail_missing", { p_ids: missing });
        st.counts.detail_missing = (st.counts.detail_missing ?? 0) + missing.length;
      }
    } catch (e) {
      if (isAuthError(e)) throw e;
      st.errors.push((e as Error).message);
    }
  });

  const { count } = await db.from("sajima_items")
    .select("source_resource_id", { count: "exact", head: true }).eq("detail_pending", true);
  st.counts.detail_remaining = count ?? -1;
}

Deno.serve(async (req) => {
  if (req.method !== "POST") return json(405, { ok: false });
  const secret = Deno.env.get("SAJIMA_COLLECT_SECRET") ?? "";
  const given = req.headers.get("x-collect-secret") ?? "";
  if (secret.length < 16 || !timingSafeEqual(secret, given)) return json(401, { ok: false });

  const apiKey = Deno.env.get("SAJIMA_ESHARE_API_KEY") ?? "";
  const db = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, {
    auth: { persistSession: false },
  });
  const opts = (await req.json().catch(() => ({}))) as { force_list?: boolean };

  // 할 일 고르기: 목록 페이지 > 상세 > 없음
  const { data: claim, error: claimErr } = await db.rpc("sajima_collect_claim_list", {
    p_force: opts.force_list === true,
    p_interval_h: LIST_INTERVAL_H,
    p_lease_s: LIST_LEASE_S,
  });
  if (claimErr) {
    console.error("sajima_collect_claim_list failed", claimErr.message);
    return json(500, { ok: false });
  }
  const slot = Array.isArray(claim) && claim.length ? (claim[0] as ListSlot) : null;
  if (!slot) {
    const { count, error } = await db.from("sajima_items")
      .select("source_resource_id", { count: "exact", head: true }).eq("detail_pending", true);
    if (error) {
      console.error("pending count failed", error.message);
      return json(500, { ok: false });
    }
    if (!count) return json(200, { ok: true, idle: true });
  }

  const startedAt = new Date();
  const { data: run, error: runErr } = await db
    .from("sajima_sync_runs").insert({ started_at: startedAt.toISOString() }).select("id").single();
  if (runErr || !run) {
    console.error("sajima_sync_runs insert failed", runErr?.message);
    if (slot) await db.rpc("sajima_collect_end_list_page", { p_cycle: slot.o_cycle, p_abort: false });
    return json(500, { ok: false });
  }

  const st: RunState = { counts: {}, errors: [], listOk: false };
  try {
    const client = new EshareClient({ key: apiKey });
    if (slot) await listStep(db, client, slot, st);
    else await detailStep(db, client, st);
  } catch (e) {
    st.errors.push((e as Error).message);
  }

  const ok = st.errors.length === 0;
  await db.from("sajima_sync_runs").update({
    finished_at: new Date().toISOString(),
    list_ok: st.listOk,
    ok,
    counts: st.counts,
    errors: st.errors.slice(0, 50),
  }).eq("id", run.id);

  // 응답에는 요약 숫자만. 상세 오류는 sajima_sync_runs 에서 본다.
  return json(ok ? 200 : 207, { ok, run_id: run.id, counts: st.counts });
});
