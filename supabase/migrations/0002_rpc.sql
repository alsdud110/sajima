-- 사지마 0002: 앱이 호출하는 RPC (anon 실행 가능, 테이블 직접 접근은 RLS 로 차단).
-- nagado 프로젝트에 함께 배포한다. 사지마의 모든 객체는 sajima_ 접두어를 쓰고 nagado 객체는 건드리지 않는다.
-- 모든 입력은 함수 안에서 다시 검증·제한한다.
set search_path = public, extensions;

-- 검색어 배열 → ILIKE 패턴 (와일드카드 이스케이프, 최대 12개·각 30자)
create or replace function public.sajima_like_patterns(p_terms text[]) returns text[]
language sql immutable set search_path = public, extensions as $$
  select coalesce(array_agg(distinct '%' || replace(replace(replace(t, '\', '\\'), '%', '\%'), '_', '\_') || '%'), '{}')
    from (select lower(left(btrim(x), 30)) t
            from unnest(coalesce(p_terms, '{}')) with ordinality u(x, n)
           where btrim(x) <> '' order by n limit 12) s;
$$;

create or replace function public.sajima_valid_category(p text) returns text
language sql immutable as $$
  select case when p in ('tools','camping','baby','living','sports','digital','mobility','event','farm','etc') then p end;
$$;

-- ---------- 검색 / 주변 목록 ----------
create or replace function public.sajima_search_items(
  p_terms     text[]           default null,
  p_category  text             default null,
  p_free_only boolean          default false,
  p_sido      text             default null,
  p_sigungu   text             default null,
  p_lat       double precision default null,
  p_lng       double precision default null,
  p_radius_m  integer          default null,
  p_sort      text             default 'distance',  -- distance | fee | relevance
  p_limit     integer          default 20,
  p_offset    integer          default 0
) returns table (
  id uuid, name text, category text, is_free boolean, rental_fee integer, fee_verified boolean,
  has_deposit_hint boolean, institution_name text, address text, sido text, sigungu text,
  latitude double precision, longitude double precision, image_url text,
  distance_m double precision, total_count bigint
)
language plpgsql stable security definer set search_path = public, extensions as $$
declare
  v_pat    text[] := sajima_like_patterns(p_terms);
  v_first  text   := case when array_length(v_pat, 1) > 0
                          then '%' || replace(replace(replace(lower(left(btrim(p_terms[1]), 30)), '\', '\\'), '%', '\%'), '_', '\_') || '%' end;
  v_cat    text   := sajima_valid_category(p_category);
  v_origin geography;
  v_radius integer;
  v_sort   text   := case when p_sort in ('distance','fee','relevance') then p_sort else 'distance' end;
  v_limit  integer := least(greatest(coalesce(p_limit, 20), 1), 100);
  v_offset integer := least(greatest(coalesce(p_offset, 0), 0), 5000);
begin
  if p_lat between 33 and 39 and p_lng between 124 and 132 then
    v_origin := st_setsrid(st_makepoint(p_lng, p_lat), 4326)::geography;
  end if;
  if v_origin is not null and p_radius_m is not null then
    v_radius := least(greatest(p_radius_m, 100), 200000);
  end if;
  if v_origin is null and v_sort = 'distance' then
    v_sort := case when array_length(v_pat, 1) > 0 then 'relevance' else 'fee' end;
  end if;

  return query
  with base as (
    select i.*,
           case when v_origin is not null and i.geog is not null then st_distance(i.geog, v_origin) end as dist,
           case when v_first is not null and i.name ilike v_first then 3
                when i.name ilike any (v_pat) then 2
                else 1 end as score
      from sajima_items i
     where i.is_active
       and (coalesce(array_length(v_pat, 1), 0) = 0 or i.search_text ilike any (v_pat))
       and (v_cat is null or i.category = v_cat)
       and (not coalesce(p_free_only, false) or i.is_free is true)
       and (p_sido is null or i.sido = p_sido)
       and (p_sigungu is null or i.sigungu = p_sigungu)
       and (v_radius is null or (i.geog is not null and st_dwithin(i.geog, v_origin, v_radius)))
  )
  select b.id, b.name, b.category, b.is_free, b.rental_fee, b.fee_verified, b.has_deposit_hint,
         b.institution_name, b.address, b.sido, b.sigungu, b.latitude, b.longitude, b.image_url,
         b.dist, count(*) over ()
    from base b
   order by
     case when v_sort = 'relevance' then -b.score end nulls last,
     case when v_sort = 'fee' then (case when b.is_free then 0 when b.rental_fee is not null then 1 else 2 end) end nulls last,
     case when v_sort = 'fee' then b.rental_fee end nulls last,
     b.dist nulls last,
     b.name, b.id
   limit v_limit offset v_offset;
end $$;

-- ---------- 지도: 화면 영역 안의 장소(같은 좌표+기관)별 묶음 ----------
create or replace function public.sajima_map_places(
  p_min_lat double precision, p_min_lng double precision,
  p_max_lat double precision, p_max_lng double precision,
  p_terms text[] default null, p_category text default null, p_free_only boolean default false
) returns table (
  place_key text, latitude double precision, longitude double precision,
  institution_name text, address text, item_count bigint, free_count bigint, top_category text
)
language sql stable security definer set search_path = public, extensions as $$
  with f as (
    select i.* from sajima_items i
     where i.is_active and i.place_key is not null
       and i.latitude  between greatest(p_min_lat, 33)  and least(p_max_lat, 39)
       and i.longitude between greatest(p_min_lng, 124) and least(p_max_lng, 132)
       and (coalesce(array_length(sajima_like_patterns(p_terms), 1), 0) = 0 or i.search_text ilike any (sajima_like_patterns(p_terms)))
       and (sajima_valid_category(p_category) is null or i.category = sajima_valid_category(p_category))
       and (not coalesce(p_free_only, false) or i.is_free is true)
  )
  select f.place_key, avg(f.latitude), avg(f.longitude), max(f.institution_name), max(f.address),
         count(*), count(*) filter (where f.is_free), mode() within group (order by f.category)
    from f group by f.place_key
   order by count(*) desc
   limit 3000;
$$;

create or replace function public.sajima_place_items(
  p_place_key text, p_terms text[] default null, p_category text default null, p_free_only boolean default false
) returns table (
  id uuid, name text, category text, is_free boolean, rental_fee integer, fee_verified boolean,
  has_deposit_hint boolean, institution_name text, address text, sido text, sigungu text,
  latitude double precision, longitude double precision, image_url text
)
language sql stable security definer set search_path = public, extensions as $$
  select i.id, i.name, i.category, i.is_free, i.rental_fee, i.fee_verified, i.has_deposit_hint,
         i.institution_name, i.address, i.sido, i.sigungu, i.latitude, i.longitude, i.image_url
    from sajima_items i
   where i.is_active and i.place_key = left(p_place_key, 200)
     and (coalesce(array_length(sajima_like_patterns(p_terms), 1), 0) = 0 or i.search_text ilike any (sajima_like_patterns(p_terms)))
     and (sajima_valid_category(p_category) is null or i.category = sajima_valid_category(p_category))
     and (not coalesce(p_free_only, false) or i.is_free is true)
   order by i.is_free desc nulls last, i.name
   limit 200;
$$;

-- ---------- 상세 ----------
create or replace function public.sajima_item_detail(p_id uuid) returns json
language sql stable security definer set search_path = public, extensions as $$
  select json_build_object(
    'id', i.id, 'source_resource_id', i.source_resource_id, 'name', i.name, 'category', i.category,
    'original_category', i.original_category, 'institution_name', i.institution_name,
    'address', i.address, 'latitude', i.latitude, 'longitude', i.longitude,
    'sido', i.sido, 'sigungu', i.sigungu,
    'rental_fee', i.rental_fee, 'fee_verified', i.fee_verified, 'deposit', i.deposit,
    'has_deposit_hint', i.has_deposit_hint, 'is_free', i.is_free, 'use_possible', i.use_possible,
    'rental_period', i.rental_period, 'eligibility', i.eligibility, 'operating_hours', i.operating_hours,
    'phone', i.phone, 'image_url', i.image_url, 'reservation_url', i.reservation_url,
    'description', i.description, 'caution', i.caution, 'usage_purpose', i.usage_purpose,
    'source_url', i.source_url, 'source_updated_at', i.source_updated_at, 'synced_at', i.synced_at,
    'is_active', i.is_active
  ) from sajima_items i where i.id = p_id;
$$;

-- ---------- 지역 선택 (데이터가 있는 시군구만, 중심 = 물품 좌표 평균) ----------
create or replace function public.sajima_region_list() returns table (
  sido text, sigungu text, item_count bigint, free_count bigint,
  center_lat double precision, center_lng double precision
)
language sql stable security definer set search_path = public, extensions as $$
  select i.sido, i.sigungu, count(*), count(*) filter (where i.is_free),
         avg(i.latitude), avg(i.longitude)
    from sajima_items i
   where i.is_active and i.sido is not null and i.sigungu is not null
   group by i.sido, i.sigungu
   order by i.sido, i.sigungu;
$$;

-- ---------- 데이터 출처·갱신 시각 ----------
create or replace function public.sajima_data_status() returns json
language sql stable security definer set search_path = public, extensions as $$
  select json_build_object(
    'last_synced_at', (select max(finished_at) from sajima_sync_runs where list_ok),
    'item_count',     (select count(*) from sajima_items where is_active),
    'free_count',     (select count(*) from sajima_items where is_active and is_free),
    'with_coords',    (select count(*) from sajima_items where is_active and geog is not null)
  );
$$;

do $$
declare f text;
begin
  foreach f in array array[
    'sajima_search_items(text[],text,boolean,text,text,double precision,double precision,integer,text,integer,integer)',
    'sajima_map_places(double precision,double precision,double precision,double precision,text[],text,boolean)',
    'sajima_place_items(text,text[],text,boolean)',
    'sajima_item_detail(uuid)', 'sajima_region_list()', 'sajima_data_status()'
  ] loop
    execute format('revoke all on function public.%s from public', f);
    execute format('grant execute on function public.%s to anon, authenticated', f);
  end loop;
end $$;
