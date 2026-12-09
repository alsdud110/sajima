# 사지마 — CLAUDE.md

공공기관(주민센터·도서관 등) 대여 물품을 찾는 Flutter 앱. 슬로건 "사지 말고, 빌려 쓰세요."
데이터: 공유누리 API → Supabase Edge Function `sajima-collect`가 수집 → 앱은 PostgREST RPC로 조회.
배포 절차·검증 이력·남은 일은 `README.md`, 기획은 `PROJECT_PLAN.md`, 데이터 조사는 `DATA_REPORT.md`.

## 명령

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # models.dart(freezed) 수정 후
flutter run                                                # 설정 없음 → 예시 데이터 모드
flutter run --dart-define-from-file=config/app.json        # 실제 데이터
flutter analyze                                            # 0건 유지
flutter test                                               # 32개
node --experimental-strip-types --test supabase/functions/sajima-collect/collect_test.ts  # 수집기 16개
```

에뮬레이터 확인: `flutter run -d emulator-5554` (Pixel_7_Pro_API_36, 1440×3120) 후
`adb -s emulator-5554 exec-out screencap -p > <scratchpad>/x.png`, 탭은 `adb shell input tap x y`.

## 구조

- `lib/data/` — `repository.dart`(Supabase RPC, dio) / `sample_repository.dart`(가상 데이터) / `providers.dart`.
  `Env.hasBackend`가 거짓이면 예시 모드로 돌고 화면에 "예시 데이터" 배지가 붙는다.
- `lib/core/config/env.dart` — `--dart-define-from-file`로 들어오는 값. 앱에는 Supabase URL·publishable 키, 카카오 네이티브 앱 키(`KAKAO_NATIVE_APP_KEY`, 공개용)만.
- `lib/core/theme/tokens.dart` — 색·간격·반경·글자 토큰. `app_theme.dart` — Material 테마.
- `lib/core/ui/motion.dart`, `text_anim.dart` — 모션·텍스트 애니메이션(app-polish 스킬 재료).
- `lib/features/*` — home, search(동의어 `synonyms.dart`), category, map(`map_pane.dart`: 카카오맵, 키 없으면 flutter_map 타일 지도 + `clustering.dart`), detail, favorites, settings, location, onboarding.
- `lib/app.dart` — go_router. 첫 실행이면 `/onboarding`으로 redirect(`OnboardingGate`, prefs `onboarded.v1`).
- `supabase/migrations/0001~0003`, `supabase/functions/sajima-collect/`(index·eshare·normalize·categorize·plan).
- `tool/` — `verify_api.mjs`(키 받은 뒤 실제 응답 확인), `fill_cron.mjs`(0003 사본 생성), `screens_test.dart`.

## 꼭 지킬 것

- **nagado Supabase 프로젝트에 같이 얹혀 있다.** 사지마 객체는 전부 `sajima_` 접두어(Edge Function은 `sajima-`).
  nagado의 테이블·함수·cron은 절대 수정·삭제하지 않는다. SQL은 여러 번 실행해도 안전하게(`if not exists`, `create or replace`).
- **비밀값**: 공유누리 인증키는 Supabase Secrets `SAJIMA_ESHARE_API_KEY`에만 둔다. 앱·저장소·대화에 붙여 넣지 않는다.
  `config/*.json`, `.env*`, `build/`, 값을 채운 0003은 커밋하지 않는다(gitignore 됨). 비밀값 파일을 읽거나 출력하지 않는다.
- RPC는 anon이 테이블·수집 함수에 직접 접근하지 못하게 되어 있다. 새 RPC도 `security definer` + 파라미터 바인딩, 권한 최소화.
- 사용자에게 보이는 오류는 일반화(`AppException.message`), 상세는 `debugPrint`로만.
- 모르는 값을 지어내지 않는다: 요금 미상은 "요금 확인 필요", 대여 가능 여부는 항상 "기관 확인 필요"(실시간 재고 없음).
- 커밋·푸시는 사용자가 요청할 때만.

## 디자인 규칙

방향: 주민센터 대여 장부·물품 꼬리표. 아이보리 종이 바탕(`bg #F7F5F0`), 가는 선, 먹색 잉크(`primary #24272C`).

- 화면 코드에 색·간격 리터럴 금지 → `AppColors`, `Gap`, `Radii`, `tabular` 사용. 간격은 4의 배수(작은 컨트롤 안 2px만 예외).
- 인주 형광펜(`accent #F5B5A1`, `HighlightText`/`MarkerHighlight`)은 **"무료"와 헤드라인 "빌려"에만**.
- 진한 인주색(`heart #D9442B`)은 **찜한 하트에만**. 하단 탭의 찜 아이콘은 다른 탭처럼 먹색.
- 먹색(primary)은 버튼·선택·핵심 숫자에만. 거리 등 메타 정보는 `textSub`/`textMuted`.
- 글꼴 Pretendard, 굵기 600 이하. 숫자는 `fontFeatures: tabular`.
- 카드 대신 hairline(`AppColors.line`), 그림자·그라데이션·이모지 금지. 카테고리 아이콘은 단색 중립(무지개색 금지).
- 시그니처 순간: 상세 화면 "대여 꼬리표" 카드(펀치 구멍 + 점선 절취선). 다른 곳에 남발하지 않는다.
- 문구: 짧은 한 문장(라벨·버튼·스낵바·오류)은 마침표 없이, "-해요" 체, 느낌표 금지. 두 문장 이상인 문단만 마침표.

## 모션 규칙 (사용자 지정)

기본 `SnackBar`·`showDialog`·`showModalBottomSheet`·`RefreshIndicator`·`CircularProgressIndicator`를 쓰지 않는다.

| 요소 | 사용 | 동작 |
|---|---|---|
| 스낵바 | `showAppSnack` | 아래에서 슬라이드, 들어올 때 easeOut / 나갈 때 easeIn, 짧게(유지 900ms) |
| 토스트 | `showAppToast` | 제자리 페이드, 짧게(유지 700ms) |
| 팝업 | `showAppPopup` | Scale in + easeOut |
| 바텀시트 | `showAppSheet` | 아래에서 슬라이드, 배경 fade로 어두워짐 |
| 좋아요 | `SpringPop` | Scale + Spring |
| 로딩 | `LinearSpinner` | Linear 일정 속도 회전 |
| 내용 로딩 | `Skeleton` | 실제 화면 모양의 회색 자리 + 왼→오 빛(shimmer). 장식 그라데이션 금지의 예외 |
| 제목·순서 | `LineStagger` | 한 줄씩 순서대로 |

스낵바 = 내 행동의 결과(찜 추가·해제, 입력 누락), 토스트 = 가벼운 상태 알림(새로 고침). 액션 버튼(실행 취소 등) 없음.
텍스트 애니메이션(`text_anim.dart`)은 한 화면에 1~2개. 지금 쓰는 곳: 홈 슬로건(LineStagger+MarkerHighlight)·검색창(WordRotator),
상세 제목(BlurInText)·"기관 확인 필요"(UnderlineDraw), 지도 개수(FlipText)·로딩(ShimmerText), 검색 개수(CountUpText)·카테고리 제목(SplitLetters),
찜·설정 개수(CountUpText), 스플래시(TypewriterMark "사지마."), 온보딩(WaveText·TypewriterText·UnderlineDraw).

## 테스트 메모

- 위젯 테스트는 `SampleRepository(latency: Duration.zero)` 주입, `OnboardingGate.done`은 기본 true(온보딩 테스트만 false).
- 애니메이션이 있는 화면은 `pumpAndSettle` 대신 `pump(100ms)` 반복. 스낵바가 남으면 마지막에 `pump(3s)`.
- 문구를 바꾸면 `test/widget_test.dart` 기대값도 같이 바꾼다.
