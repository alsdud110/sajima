# 사지마 — 사지 말고, 빌려 쓰세요

공공기관이 무료나 싼값에 빌려주는 물품(공구·캠핑·육아용품 등)을 내 주변에서 찾는 Flutter 앱입니다.
데이터는 공유누리 OPEN API(행정안전부)에서 가져옵니다.

- 데이터 조사: [DATA_REPORT.md](DATA_REPORT.md) · 설계: [PROJECT_PLAN.md](PROJECT_PLAN.md)
- 구조: 공유누리 API → Supabase Edge Function `sajima-collect`(정규화) → Postgres/PostGIS → 앱(RPC만 호출)
- **Supabase는 nagado 프로젝트를 함께 쓴다.** 사지마의 모든 객체는 `sajima_` 접두어(함수는 `sajima-collect`)로 분리돼 있고, nagado의 테이블·함수·비밀값은 건드리지 않는다.

## 실행

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run                                          # 설정 없음 → "예시 데이터" 모드 (가상 데이터, 배지 표시)
flutter run --dart-define-from-file=config/app.json  # 실제 데이터
```

`config/app.json`은 gitignore 대상입니다. 형식은 `config/app.example.json`을 참고하세요.
앱에는 Supabase publishable(anon) 키만 들어갑니다. **공유누리 인증키는 서버에만 둡니다.**

## 검증

```bash
flutter analyze                                                              # 0건
flutter test                                                                 # 30개
node --experimental-strip-types --test supabase/functions/sajima-collect/collect_test.ts   # 수집기 16개
ESHARE_API_KEY=... node tool/verify_api.mjs --full                           # 키 수령 후 실제 응답 검증
flutter test tool/screens_test.dart                                          # 화면 PNG → build/screens/
```

SQL은 Docker `postgis/postgis:16-3.4`에서 검증했습니다. nagado 대역 객체(`collect_runs`, `regions`, 이름이 같은 `items`, `today_conditions`)를 먼저 만든 DB에 0001·0002를 두 번씩 실행해, 기존 객체가 그대로 남는 것과 사지마 RPC 동작, LIKE 이스케이프, anon 권한 차단을 확인했습니다.
0003은 vault·pg_cron·pg_net이 필요해 Supabase에서만 실행합니다.

## 서버 배포 (nagado Supabase 프로젝트 대시보드)

| 사지마가 만드는 것 | 이름 |
|---|---|
| 테이블 | `sajima_items`, `sajima_sync_runs`, `sajima_list_cursor` |
| 앱용 RPC | `sajima_search_items`, `sajima_map_places`, `sajima_place_items`, `sajima_item_detail`, `sajima_region_list`, `sajima_data_status` |
| 수집용 함수 | `sajima_collect_claim_list`, `sajima_collect_seen_page`, `sajima_collect_finish_list`, `sajima_collect_end_list_page`, `sajima_collect_mark_pending`, `sajima_collect_detail_missing`, `sajima_trigger_collect` (0001의 `sajima_collect_apply_list`는 더 안 씀) |
| Edge Function | `sajima-collect` (nagado의 `collect`와 별개) |
| Function Secrets | `SAJIMA_ESHARE_API_KEY`, `SAJIMA_COLLECT_SECRET` |
| Vault / cron | `sajima_collect_url`, `sajima_collect_secret` / 작업 `sajima-collect` |

확장 기능(postgis, pg_trgm, pg_cron, pg_net)은 `if not exists`라 이미 있으면 그대로 둔다. 없던 postgis·pg_trgm은 새로 켜진다.

1. **SQL Editor**: `supabase/migrations/0001_init.sql` → `0002_rpc.sql` 순서로 실행. 여러 번 실행해도 안전하다. (0003 다음에 `0004_chunked_collect.sql`도 실행)
2. **Edge Functions → Deploy a new function → 이름 `sajima-collect`**: `supabase/functions/sajima-collect/`의 `index.ts`, `eshare.ts`, `normalize.ts`, `categorize.ts`, `plan.ts` 5개를 올린다(테스트 파일 제외). **Verify JWT 끄기.**
3. **Edge Functions → Secrets**: `SAJIMA_ESHARE_API_KEY`(공유누리 인증키), `SAJIMA_COLLECT_SECRET`(16자 이상 무작위)
4. `0003_cron.sql`의 `<PROJECT_REF>`(nagado 프로젝트 ref)와 `<SAJIMA_COLLECT_SECRET>`을 바꿔 SQL Editor에서 실행(원본 파일에는 저장하지 않는다).
   `node tool/fill_cron.mjs`를 실행하면 비밀값을 만들어 `.env.sajima`에 저장하고, 값을 채운 사본 `build/sajima/0003_cron.local.sql`을 만든다(둘 다 커밋되지 않는다). 같은 `SAJIMA_COLLECT_SECRET`을 3번 Secrets에 넣는다.
5. `0004_chunked_collect.sql` 실행(수집을 1페이지·300건 단위로 나누고 cron을 1분마다로 바꾼다. Edge Function CPU 한도 대응).
6. 첫 동기화: `select public.sajima_trigger_collect(true);`
   - 결과: `select id, list_ok, ok, counts, errors from sajima_sync_runs order by id desc limit 3;`
   - 목록은 1분에 1페이지(17페이지, 약 17분), 상세는 1분에 300건(약 55분)씩 채워진다. 진행 위치: `select * from sajima_list_cursor;`
7. 앱의 `config/app.json`에는 nagado 프로젝트의 URL·publishable 키를 넣는다(nagado의 `config/supabase.json`과 같은 값).

## 남은 일

- [x] 공유누리 인증키 수령·실제 응답 확인(2026-12-09): 16,193건, 좌표 99.4%, 이미지 97.8%. 상세 응답에 `amt1`/`amt2` 없음 → 유료 물품 요금은 "요금 확인 필요". 상세 이미지 필드는 `bnrImgFileUrl`
- [ ] 위 배포 후 실제 데이터로 앱 확인
- [ ] 카카오맵: 카카오 디벨로퍼스 앱(패키지 `com.sajima.app`, 키 해시 등록, 카카오맵 사용 ON) → `config/app.json`에 `KAKAO_NATIVE_APP_KEY`. 키가 없으면 타일 지도로 돈다
- [ ] 출시 전: 릴리스 키 해시를 카카오에 추가, 앱 아이콘·스플래시, iOS 빌드(macOS 필요), 위치기반서비스 신고 여부 확인
