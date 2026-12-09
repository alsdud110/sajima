-- 사지마 0001: 스키마. 여러 번 실행해도 안전하게 작성.
-- nagado 프로젝트에 함께 배포한다. 사지마의 모든 객체는 sajima_ 접두어를 쓰고 nagado 객체는 건드리지 않는다.
-- Supabase 는 확장을 extensions 스키마에 둔다. 함수들은 search_path 에 extensions 를 포함한다.
create schema if not exists extensions;
create extension if not exists postgis with schema extensions;
create extension if not exists pg_trgm with schema extensions;
set search_path = public, extensions;

create table if not exists public.sajima_items (
  id                     uuid primary key default gen_random_uuid(),
  source_resource_id     text not null unique,          -- 공유누리 rsrcNo
  name                   text not null,                 -- 표시용(자산번호 제거)
  normalized_name        text not null,
  category               text not null default 'etc',   -- 앱 카테고리 id
  original_category      text,                          -- rsrcClsNm
  original_category_code text,                          -- rsrcClsCd
  institution_name       text,
  address                text,
  latitude               double precision,
  longitude              double precision,
  geog                   geography(Point, 4326) generated always as (
                           case when latitude is not null and longitude is not null
                                then st_setsrid(st_makepoint(longitude, latitude), 4326)::geography end
                         ) stored,
  region                 text,
  sido                   text,
  sigungu                text,
  sgg_code               text,
  rental_fee             integer,                       -- 원. 무료=0, 모름=null
  fee_verified           boolean not null default false,
  deposit                integer,                       -- 명세에 없음 → null
  has_deposit_hint       boolean not null default false,
  is_free                boolean,
  use_possible           boolean,
  rental_period          text,
  eligibility            text,
  operating_hours        text,
  phone                  text,
  image_url              text,
  reservation_url        text,
  description            text,
  caution                text,
  usage_purpose          text,
  search_keywords        text[] not null default '{}',
  search_text            text not null default '',
  source_url             text not null,
  source_updated_at      date,
  place_key              text,
  is_active              boolean not null default true,
  -- 수집 관리
  list_fingerprint       text,
  detail_pending         boolean not null default true,
  detail_synced_at       timestamptz,
  detail_fail_count      integer not null default 0,
  first_seen_at          timestamptz not null default now(),
  last_seen_at           timestamptz,
  synced_at              timestamptz not null default now(),
  constraint sajima_items_category_chk check (category in
    ('tools','camping','baby','living','sports','digital','mobility','event','farm','etc')),
  constraint sajima_items_lat_chk check (latitude is null or latitude between 33 and 39),
  constraint sajima_items_lng_chk check (longitude is null or longitude between 124 and 132)
);

create index if not exists sajima_items_geog_idx     on public.sajima_items using gist (geog) where is_active;
create index if not exists sajima_items_search_trgm  on public.sajima_items using gin (search_text gin_trgm_ops) where is_active;
create index if not exists sajima_items_category_idx on public.sajima_items (category) where is_active;
create index if not exists sajima_items_region_idx   on public.sajima_items (sido, sigungu) where is_active;
create index if not exists sajima_items_place_idx    on public.sajima_items (place_key) where is_active;
create index if not exists sajima_items_pending_idx  on public.sajima_items (detail_fail_count, source_resource_id) where detail_pending;

create table if not exists public.sajima_sync_runs (
  id          bigserial primary key,
  started_at  timestamptz not null default now(),
  finished_at timestamptz,
  list_ok     boolean not null default false,
  ok          boolean,
  counts      jsonb not null default '{}',
  errors      jsonb not null default '[]'
);
create index if not exists sajima_sync_runs_list_idx on public.sajima_sync_runs (started_at desc) where list_ok;

-- RLS: 정책 없음 = anon/authenticated 직접 조회 불가. 앱은 security definer RPC 만 쓴다.
alter table public.sajima_items enable row level security;
alter table public.sajima_sync_runs enable row level security;
revoke all on public.sajima_items, public.sajima_sync_runs from anon, authenticated;
-- 수집 Edge Function(service_role)용. 새 프로젝트는 자동 부여가 없을 수 있어 명시한다.
grant select, insert, update, delete on public.sajima_items, public.sajima_sync_runs to service_role;
grant usage, select on sequence public.sajima_sync_runs_id_seq to service_role;

-- ---------- 수집 함수 전용 (service_role 만) ----------

create or replace function public.sajima_collect_apply_list(
  p_seen text[], p_pending jsonb, p_deactivate text[], p_seen_at timestamptz
) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  update sajima_items set last_seen_at = p_seen_at, is_active = true
   where source_resource_id = any(p_seen);

  update sajima_items i set detail_pending = true, list_fingerprint = p.fp, is_active = true
    from (select x->>'id' as id, x->>'fingerprint' as fp
            from jsonb_array_elements(coalesce(p_pending, '[]'::jsonb)) x) p
   where i.source_resource_id = p.id;

  update sajima_items set is_active = false, synced_at = now()
   where source_resource_id = any(p_deactivate);
end $$;

create or replace function public.sajima_collect_detail_missing(p_ids text[]) returns void
language sql security definer set search_path = public, extensions as $$
  update sajima_items
     set detail_fail_count = detail_fail_count + 1,
         detail_pending = (detail_fail_count + 1) < 3
   where source_resource_id = any(p_ids);
$$;

revoke all on function public.sajima_collect_apply_list(text[], jsonb, text[], timestamptz) from public, anon, authenticated;
revoke all on function public.sajima_collect_detail_missing(text[]) from public, anon, authenticated;
grant execute on function public.sajima_collect_apply_list(text[], jsonb, text[], timestamptz) to service_role;
grant execute on function public.sajima_collect_detail_missing(text[]) to service_role;
