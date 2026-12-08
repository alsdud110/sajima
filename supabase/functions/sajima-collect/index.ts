// 사지마 수집 Edge Function `sajima-collect` (Deno). nagado 프로젝트에 함께 배포 — nagado 의 `collect` 와 별개.
// pg_cron 이 15분마다 호출 → (하루 1회) 목록 단계 + 대기 중인 상세 단계.
// 비밀값(Edge Function Secrets): SAJIMA_ESHARE_API_KEY, SAJIMA_COLLECT_SECRET (nagado 비밀값과 구분)
// 자동 제공: SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY
// Verify JWT 는 끄고, 헤더 x-collect-secret 로 막는다.
import { createClient } from "npm:@supabase/supabase-js@2";
import { DETAIL_BATCH, EshareClient, EshareError } from "./eshare.ts";
import { rowFromDetail } from "./normalize.ts";
import { chunk, planList, pool } from "./plan.ts";
import type { ExistingItem } from "./plan.ts";

const LIST_INTERVAL_H = 20;
const MAX_DETAIL_BATCHES_PER_RUN = 40;
const CONCURRENCY = 4;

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

  const startedAt = new Date();
  const counts: Record<string, number> = {};
  const errors: string[] = [];
  let listOk = false;

  const { data: run, error: runErr } = await db
    .from("sajima_sync_runs").insert({ started_at: startedAt.toISOString() }).select("id").single();
  if (runErr || !run) {
    console.error("sajima_sync_runs insert failed", runErr?.message);
    return json(500, { ok: false });
  }

  try {
    const client = new EshareClient({ key: apiKey });

    // ---------- 목록 단계 ----------
    const { data: lastList } = await db
      .from("sajima_sync_runs").select("started_at").eq("list_ok", true)
      .order("started_at", { ascending: false }).limit(1).maybeSingle();
    const lastListAt = lastList ? new Date(lastList.started_at) : null;
    const needList = opts.force_list === true || !lastListAt ||
      startedAt.getTime() - lastListAt.getTime() > LIST_INTERVAL_H * 3_600_000;

    if (needList) {
      try {
        const listed = await client.listAll();
        counts.listed = listed.length;

        // 수정일 증분 조회: 목록 값이 같아도 상세가 바뀐 자원을 찾는다 (실패해도 진행)
        const changed = new Set<string>();
        if (lastListAt) {
          try {
            const since = ymdKst(new Date(lastListAt.getTime() - 86_400_000));
            for (const r of await client.listAll({ updBgngYmd: since, updEndYmd: ymdKst(startedAt) })) {
              if (typeof r.rsrcNo === "string") changed.add(r.rsrcNo);
            }
            counts.changed = changed.size;
          } catch (e) {
            errors.push(`incremental: ${(e as Error).message}`);
          }
        }

        const existing: ExistingItem[] = [];
        for (let from = 0; ; from += 1000) {
          const { data, error } = await db.from("sajima_items")
            .select("source_resource_id,list_fingerprint,detail_synced_at,is_active")
            .order("source_resource_id").range(from, from + 999);
          if (error) throw new Error(`existing: ${error.message}`);
          existing.push(...(data as ExistingItem[]));
          if (!data || data.length < 1000) break;
        }

        const plan = planList(existing, listed, changed, startedAt);
        counts.inserted = plan.inserts.length;
        counts.marked_pending = plan.markPending.length;
        counts.deactivated = plan.deactivate.length;
        counts.skipped_invalid = plan.skippedInvalid;
        if (!plan.safe) errors.push(`list: 건수가 비정상적으로 적어 삭제 처리 생략 (${plan.seen.length + plan.inserts.length}건)`);

        const now = startedAt.toISOString();
        for (const part of chunk(plan.inserts, 500)) {
          const { error } = await db.from("sajima_items").upsert(
            part.map((r) => ({ ...r, last_seen_at: now, synced_at: now })),
            { onConflict: "source_resource_id" },
          );
          if (error) throw new Error(`insert: ${error.message}`);
        }
        const { error: applyErr } = await db.rpc("sajima_collect_apply_list", {
          p_seen: plan.seen,
          p_pending: plan.markPending,
          p_deactivate: plan.deactivate,
          p_seen_at: now,
        });
        if (applyErr) throw new Error(`apply: ${applyErr.message}`);
        listOk = true;
      } catch (e) {
        if (e instanceof EshareError && (e.status === 401 || e.status === 403)) throw e;
        errors.push((e as Error).message);
      }
    }

    // ---------- 상세 단계 ----------
    const { data: pending, error: pendErr } = await db.from("sajima_items")
      .select("source_resource_id").eq("detail_pending", true)
      .order("detail_fail_count").order("source_resource_id")
      .limit(MAX_DETAIL_BATCHES_PER_RUN * DETAIL_BATCH);
    if (pendErr) throw new Error(`pending: ${pendErr.message}`);
    const ids = (pending ?? []).map((p) => p.source_resource_id as string);
    counts.detail_requested = ids.length;
    counts.detail_saved = 0;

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
          counts.detail_saved += rows.length;
        }
        const missing = batch.filter((id) => !got.has(id));
        if (missing.length) {
          await db.rpc("sajima_collect_detail_missing", { p_ids: missing });
          counts.detail_missing = (counts.detail_missing ?? 0) + missing.length;
        }
      } catch (e) {
        if (e instanceof EshareError && (e.status === 401 || e.status === 403)) throw e;
        errors.push((e as Error).message);
      }
    });

    const { count } = await db.from("sajima_items")
      .select("source_resource_id", { count: "exact", head: true }).eq("detail_pending", true);
    counts.detail_remaining = count ?? -1;
  } catch (e) {
    errors.push((e as Error).message);
  }

  const ok = errors.length === 0;
  await db.from("sajima_sync_runs").update({
    finished_at: new Date().toISOString(),
    list_ok: listOk,
    ok,
    counts,
    errors: errors.slice(0, 50),
  }).eq("id", run.id);

  // 응답에는 요약 숫자만. 상세 오류는 sajima_sync_runs 에서 본다.
  return json(ok ? 200 : 207, { ok, run_id: run.id, counts });
});
