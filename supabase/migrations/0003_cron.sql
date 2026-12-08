-- 사지마 0003: 15분마다 collect 호출 (목록은 함수가 하루 1회만 받는다).
-- nagado 프로젝트에 함께 배포한다. 사지마의 모든 객체는 sajima_ 접두어를 쓰고 nagado 객체는 건드리지 않는다.
-- 실행 전 아래 두 값을 바꾼다:
--   <PROJECT_REF>     : Supabase 프로젝트 ref (대시보드 URL 의 그 값)
--   <SAJIMA_COLLECT_SECRET>  : Edge Function Secrets 의 SAJIMA_COLLECT_SECRET 와 같은 값 (16자 이상 무작위)
-- 비밀값은 Vault 에만 둔다. 이 파일에 실제 값을 넣은 채로 커밋하지 않는다.
create extension if not exists pg_cron;
create extension if not exists pg_net;

do $$
begin
  if not exists (select 1 from vault.secrets where name = 'sajima_collect_url') then
    perform vault.create_secret('https://<PROJECT_REF>.supabase.co/functions/v1/sajima-collect', 'sajima_collect_url');
  end if;
  if not exists (select 1 from vault.secrets where name = 'sajima_collect_secret') then
    perform vault.create_secret('<SAJIMA_COLLECT_SECRET>', 'sajima_collect_secret');
  end if;
end $$;

create or replace function public.sajima_trigger_collect(p_force_list boolean default false) returns bigint
language plpgsql security definer set search_path = public as $$
declare
  v_url text := (select decrypted_secret from vault.decrypted_secrets where name = 'sajima_collect_url');
  v_secret text := (select decrypted_secret from vault.decrypted_secrets where name = 'sajima_collect_secret');
begin
  if v_url is null or v_url like '%<PROJECT_REF>%' or v_secret is null or v_secret like '<%' then
    raise notice 'sajima: Vault 값이 설정되지 않아 호출하지 않음';
    return null;
  end if;
  return net.http_post(
    url := v_url,
    headers := jsonb_build_object('Content-Type', 'application/json', 'x-collect-secret', v_secret),
    body := jsonb_build_object('force_list', p_force_list),
    timeout_milliseconds := 150000
  );
end $$;
revoke all on function public.sajima_trigger_collect(boolean) from public, anon, authenticated;

select cron.unschedule(jobid) from cron.job where jobname = 'sajima-collect';
select cron.schedule('sajima-collect', '*/15 * * * *', $$ select public.sajima_trigger_collect(false); $$);

-- 수동 실행 (첫 동기화 등):
--   select public.sajima_trigger_collect(true);
-- 결과 확인:
--   select id, started_at, finished_at, list_ok, ok, counts, errors from sajima_sync_runs order by id desc limit 5;
