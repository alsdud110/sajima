-- 사지마 0004: 수집을 잘게 나눈다. 여러 번 실행해도 안전하게 작성.
-- 이유: Edge Function 은 호출당 CPU 시간이 짧아(WORKER_RESOURCE_LIMIT), 목록 16,000건을 한 번에 처리할 수 없다.
--   목록: 호출 1번 = 1페이지(1,000건). 진행 위치는 sajima_list_cursor 에 둔다.
--         사라진 자원은 순회가 끝난 뒤 last_seen_at 으로 한 번에 비활성화한다.
--   상세: 호출 1번 = 300건. cron 은 1분마다 부르고, 할 일이 없으면 함수가 바로 끝난다.
-- nagado 객체는 건드리지 않는다. 사지마 객체는 모두 sajima_ 접두어.

-- 0001 에 나중에 넣은 권한 (이미 0001 을 실행한 DB 용)
grant select, insert, update, delete on public.sajima_items, public.sajima_sync_runs to service_role;
grant usage, select on sequence public.sajima_sync_runs_id_seq to service_role;

create table if not exists public.sajima_list_cursor (
  id                smallint primary key default 1 check (id = 1),
  cycle_started_at  timestamptz,   -- 진행 중인 목록 순회의 시작 시각 (null = 진행 중 아님)
  next_page         integer not null default 1,
  lease_until       timestamptz,   -- 한 페이지를 처리하는 동안 다른 호출이 끼어들지 않게
  last_completed_at timestamptz
);
insert into public.sajima_list_cursor (id) values (1) on conflict (id) do nothing;
alter table public.sajima_list_cursor enable row level security;
revoke all on public.sajima_list_cursor from anon, authenticated;

-- 목록 페이지 하나를 맡는다. 진행 중인 순회가 없으면 (강제이거나 주기가 지났을 때) 새로 시작한다.
-- 맡을 페이지가 없으면 행 없이 끝난다.
create or replace function public.sajima_collect_claim_list(
  p_force boolean, p_interval_h integer, p_lease_s integer
) returns table (o_cycle timestamptz, o_page integer, o_new boolean)
language plpgsql security definer set search_path = public as $$
declare
  c public.sajima_list_cursor%rowtype;
  v_new boolean := false;
begin
  insert into sajima_list_cursor (id) values (1) on conflict (id) do nothing;
  select * into c from sajima_list_cursor where id = 1 for update;
  if c.lease_until is not null and c.lease_until > now() then
    return;
  end if;
  -- 2시간 넘게 끝나지 않은 순회는 삭제 처리 없이 버린다
  if c.cycle_started_at is not null and c.cycle_started_at < now() - interval '2 hours' then
    c.cycle_started_at := null;
    update sajima_list_cursor set cycle_started_at = null, next_page = 1 where id = 1;
  end if;
  if c.cycle_started_at is null then
    if not (p_force or c.last_completed_at is null
            or c.last_completed_at < now() - make_interval(hours => p_interval_h)) then
      return;
    end if;
    c.cycle_started_at := now();
    c.next_page := 1;
    v_new := true;
  end if;
  update sajima_list_cursor
     set cycle_started_at = c.cycle_started_at,
         next_page = c.next_page + 1,
         lease_until = now() + make_interval(secs => p_lease_s)
   where id = 1;
  o_cycle := c.cycle_started_at;
  o_page := c.next_page;
  o_new := v_new;
  return next;
end $$;

-- 페이지 처리 끝: 맡은 것을 풀어 준다. p_abort 면 순회를 버린다(다음 호출이 1페이지부터 다시).
create or replace function public.sajima_collect_end_list_page(p_cycle timestamptz, p_abort boolean)
returns void
language sql security definer set search_path = public as $$
  update sajima_list_cursor
     set lease_until = null,
         cycle_started_at = case when p_abort then null else cycle_started_at end,
         next_page = case when p_abort then 1 else next_page end
   where id = 1 and cycle_started_at = p_cycle;
$$;

-- 한 페이지에서 본 자원 표시. 상세를 다시 받아야 하면 detail_pending. 테이블에 없는 id 를 돌려준다.
create or replace function public.sajima_collect_seen_page(p_items jsonb, p_stale_before timestamptz)
returns text[]
language plpgsql security definer set search_path = public as $$
declare
  v_missing text[];
begin
  with x as (
    select e->>'id' as id, e->>'fp' as fp
      from jsonb_array_elements(coalesce(p_items, '[]'::jsonb)) e
  ), u as (
    update sajima_items i
       set last_seen_at = now(),
           detail_pending = i.detail_pending or not i.is_active
                            or i.list_fingerprint is distinct from x.fp
                            or i.detail_synced_at is null or i.detail_synced_at < p_stale_before,
           is_active = true,
           list_fingerprint = x.fp
      from x
     where i.source_resource_id = x.id
    returning i.source_resource_id
  )
  select coalesce(array_agg(x.id), '{}') into v_missing
    from x where x.id not in (select source_resource_id from u);
  return v_missing;
end $$;

-- 수정일 증분 조회로 찾은 자원은 상세를 다시 받는다.
create or replace function public.sajima_collect_mark_pending(p_ids text[])
returns integer
language sql security definer set search_path = public as $$
  with u as (
    update sajima_items set detail_pending = true
     where source_resource_id = any(p_ids) and not detail_pending
    returning 1
  )
  select count(*)::integer from u;
$$;

-- 순회 끝: 이번에 보이지 않은 자원 비활성화. 본 건수가 비정상적으로 적으면 비활성화하지 않는다.
-- last_seen_at 은 DB 시각(now())이라 시계 차이는 없지만, 여유로 5분을 둔다.
create or replace function public.sajima_collect_finish_list(p_cycle timestamptz, p_min_ratio double precision)
returns json
language plpgsql security definer set search_path = public as $$
declare
  v_seen integer;
  v_active integer;
  v_safe boolean;
  v_deact integer := 0;
begin
  perform 1 from sajima_list_cursor where id = 1 and cycle_started_at = p_cycle for update;
  if not found then
    return json_build_object('ok', false);
  end if;
  select count(*) filter (where last_seen_at >= p_cycle - interval '5 minutes'),
         count(*) filter (where is_active)
    into v_seen, v_active
    from sajima_items;
  v_safe := v_seen > 0 and v_seen >= v_active * p_min_ratio;
  if v_safe then
    update sajima_items set is_active = false, synced_at = now()
     where is_active and (last_seen_at is null or last_seen_at < p_cycle - interval '5 minutes');
    get diagnostics v_deact = row_count;
  end if;
  update sajima_list_cursor
     set cycle_started_at = null, next_page = 1, lease_until = null, last_completed_at = now()
   where id = 1;
  return json_build_object('ok', true, 'safe', v_safe, 'seen', v_seen, 'deactivated', v_deact);
end $$;

revoke all on function public.sajima_collect_claim_list(boolean, integer, integer) from public, anon, authenticated;
revoke all on function public.sajima_collect_end_list_page(timestamptz, boolean) from public, anon, authenticated;
revoke all on function public.sajima_collect_seen_page(jsonb, timestamptz) from public, anon, authenticated;
revoke all on function public.sajima_collect_mark_pending(text[]) from public, anon, authenticated;
revoke all on function public.sajima_collect_finish_list(timestamptz, double precision) from public, anon, authenticated;
grant execute on function public.sajima_collect_claim_list(boolean, integer, integer) to service_role;
grant execute on function public.sajima_collect_end_list_page(timestamptz, boolean) to service_role;
grant execute on function public.sajima_collect_seen_page(jsonb, timestamptz) to service_role;
grant execute on function public.sajima_collect_mark_pending(text[]) to service_role;
grant execute on function public.sajima_collect_finish_list(timestamptz, double precision) to service_role;

-- cron: 15분 → 1분. (0003 을 이미 실행한 DB 용. pg_cron 이 없으면 건너뛴다)
do $$
begin
  if exists (select 1 from pg_extension where extname = 'pg_cron') then
    perform cron.unschedule(jobid) from cron.job where jobname = 'sajima-collect';
    perform cron.schedule('sajima-collect', '* * * * *', 'select public.sajima_trigger_collect(false);');
  end if;
end $$;
