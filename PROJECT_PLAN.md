# 사지마 — 프로젝트 계획

> 사지 말고, 빌려 쓰세요. 공공기관이 무료나 싼값에 빌려주는 물품을 내 주변에서 찾는 앱.

## 아키텍처

```
공유누리 OPEN API ──(pg_cron 15분마다 호출, 하루 1회 전체 목록)──> Edge Function `sajima-collect`
        │                                                     │ 정규화·분류·중복 제거
        ▼                                                     ▼
   (인증키는 Vault에만 저장)                    Postgres + PostGIS `sajima_items`, `sajima_sync_runs`
                                                              │ RPC만 공개(RLS: 테이블 직접 조회 불가)
                                                              ▼
                                         Flutter 앱 (Dio → /rest/v1/rpc/*, anon 키)
```

- 앱은 공유누리를 직접 호출하지 않는다. 키도 앱에 넣지 않는다.
- 앱에 들어가는 비밀값은 Supabase publishable(anon) 키뿐이다. 빌드할 때 `--dart-define-from-file=config/app.json`으로 넣고, 이 파일은 gitignore한다.
- 설정 파일이 없으면 **예시 데이터 모드**로 실행된다. 화면에 "예시 데이터" 배지가 상시 표시된다.

## 수집 동작 (supabase/functions/sajima-collect)

1. **목록 단계**(마지막 전체 목록이 20시간보다 오래됐을 때)
   - `rsrc/list/020000`을 1000건씩 끝까지 받는다.
   - 모두 성공했을 때만 이번에 보이지 않은 자원을 `is_active=false`로 바꾼다(삭제 처리). 중간에 실패하면 삭제 처리를 하지 않고 기존 데이터를 그대로 둔다.
   - 새 자원, 목록 값이 바뀐 자원(지문 해시 비교), 상세를 받은 지 7일이 지난 자원은 `detail_pending=true`로 표시한다.
2. **상세 단계**
   - 대기 중인 자원을 100건씩 상세 API로 받아 정규화한 뒤 upsert한다.
   - 한 번 실행할 때 최대 40묶음(4,000건)까지만 처리하고, 나머지는 다음 실행에서 이어 간다.
   - `delYn='Y'`인 자원은 비활성으로 바꾼다.
3. 호출이 실패하면 3회 재시도한다(지수 백오프). 그래도 실패하면 `sajima_sync_runs.errors`에 기록하고 기존 데이터는 그대로 둔다.
4. 결과 요약은 `sajima_sync_runs`에 남긴다. 앱 설정 화면의 "마지막 갱신" 시각은 마지막 성공 실행에서 가져온다.

## DB (supabase/migrations)

- `0001_init.sql`: extension(postgis, pg_trgm), `sajima_items`, `sajima_sync_runs`, 인덱스, RLS
- **nagado Supabase 프로젝트에 함께 배포**: 모든 객체·비밀값·cron 작업에 `sajima_` 접두어, nagado 객체는 변경하지 않음
- `0002_rpc.sql`: `sajima_search_items`, `sajima_map_places`, `sajima_place_items`, `sajima_item_detail`, `sajima_region_list`, `sajima_data_status`
- `0003_cron.sql`: Vault 비밀값 + pg_cron 15분마다 실행

검색은 `search_text`(정규화 이름 + 키워드 + 카테고리 + 기관명) 컬럼에 trigram 인덱스를 걸고 ILIKE로 찾는다.
동의어는 앱이 펼쳐서 보낸다(`p_terms text[]`). 예: "드릴" → [드릴, 전동드릴, 충전드릴, 임팩드릴, 해머드릴].
거리는 `geography(Point)`에 GiST 인덱스를 걸어 계산한다(`ST_DWithin`, `ST_Distance`).
좌표가 없는 물품은 거리순 결과에서 맨 뒤에 놓고 거리를 표시하지 않는다. 반경 검색에서는 빠지며, 지역 검색으로는 찾을 수 있다.

## 앱 구조 (Feature-first)

```
lib/
  main.dart · app.dart(GoRouter + 하단 탭 4개)
  core/   config(env) · theme(tokens, theme) · network(dio) · format(거리·요금) · widgets(공용 상태 화면)
  data/   models(freezed: RentalItem, MapPlace, Region, DataStatus) · repository(Supabase / Sample) · sample_data
  features/
    home/       홈: 지역, 검색창, 자주 찾는 검색어, 카테고리, 주변 무료, 가까운 물품
    search/     검색 결과 + 필터 시트(무료/카테고리/반경/정렬) · synonyms(동의어 사전)
    category/   카테고리 정의(아이콘·색) · 카테고리별 목록(검색 화면 재사용)
    map/        flutter_map + 직접 구현한 격자 클러스터(clustering.dart) · 이 지역 재검색 · 목록 전환 · 기관 시트
    detail/     물품 상세(요금·보증금·이용조건·기관·길찾기·예약·찜·공유·출처)
    favorites/  찜(로컬 shared_preferences, 물품 요약 함께 저장)
    location/   위치 권한·현재 위치 · 지역 선택(시도→시군구)
    settings/   지역, 위치 권한, 데이터 출처·갱신 시각, 오픈소스 라이선스
```

상태 관리는 Riverpod(Notifier/FutureProvider)으로 한다. 모델은 Freezed와 json_serializable로 만든다.

## 화면 상태

모든 목록과 상세 화면은 다음 네 상태를 각각 디자인한다.
- **로딩**: 스켈레톤
- **빈 결과**: 다른 검색어·반경 확대 제안
- **네트워크 오류**: 다시 시도 버튼
- **위치 거부**: 지역을 직접 선택하는 화면으로 연결

## MVP 체크리스트

- [x] 데이터 조사 · DATA_REPORT.md
- [x] 수집 함수 · 정규화 · 분류 규칙 + 단위 테스트
- [x] DB 스키마 · RPC
- [x] Flutter 디자인 시스템 · 하단 탭 4개
- [x] 홈 · 검색(동의어) · 필터·정렬 · 카테고리
- [x] 지도(클러스터, 이 지역 재검색, 목록 전환)
- [x] 상세 · 예약 링크 · 길찾기 · 공유
- [x] 찜(로컬)
- [x] 상태 화면 · 출처·갱신 시각 표시
- [ ] **인증키 수령 후** 실제 응답 검증(DATA_REPORT §11) → `FIELD_MAP` 확정 → 첫 동기화
- [ ] Supabase 프로젝트에 마이그레이션·함수 배포
- [ ] 출시 전 지도 타일을 VWorld로 교체, 앱 아이콘·스플래시

## 하지 않는 것 (MVP)

자체 결제·예약, 회원가입, 채팅, 개인 간 대여, 리뷰, AI 추천, 광고, 포털 스크래핑
