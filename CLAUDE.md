# 사지마 — CLAUDE.md

공공기관(주민센터·도서관 등) 대여 물품을 찾는 Flutter 앱. 슬로건 "사지 말고, 빌려 쓰세요."
데이터: 공유누리 API → Supabase Edge Function `sajima-collect`가 수집 → 앱은 PostgREST RPC로 조회.
배포 절차·검증 이력은 `README.md`, 남은 일은 이 파일 맨 아래, 기획은 `PROJECT_PLAN.md`, 데이터 조사는 `DATA_REPORT.md`.

## 명령

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # models.dart(freezed) 수정 후
flutter run                                                # 설정 없음 → 예시 데이터 모드
flutter run --dart-define-from-file=config/app.json        # 실제 데이터
flutter run --dart-define=PREVIEW=true                     # 미리보기: assets/preview/items.json (tool/preview_from_samples.ts 로 생성)
flutter analyze                                            # 0건 유지
flutter test                                               # 32개
node --experimental-strip-types --test supabase/functions/sajima-collect/collect_test.ts  # 수집기 16개
tool/record_flow.sh ios|android [출력.mp4]                  # 앱 삭제 → 첫 실행 전체 흐름 자동 조작 + 녹화
LOCATION=deny tool/record_flow.sh ios|android x.mp4 integration_test/region_flow_test.dart  # 권한 거부 → 지역 고르기 흐름
DEV=<시뮬 id> SHOTS=build/store/ios_6.9 tool/record_flow.sh ios x.mp4 integration_test/store_shots_test.dart  # 스토어 스크린샷 6장(상태 표시줄 9:41)
python3 tool/store_marketing.py                            # 캡처 + 홍보 문구 → build/store/upload/<기기>/01~05.png
flutter build appbundle --release --dart-define-from-file=config/app.json  # 스토어용 (업로드 키로 서명)
flutter build ipa --release --dart-define-from-file=config/app.json        # TestFlight. pubspec 빌드 번호(+N)를 올려야 업로드된다
```

- 시뮬레이터·에뮬레이터는 손으로 탭할 수 없다. 흐름 확인은 `tool/record_flow.sh`(`integration_test/full_flow_test.dart`),
  화면 하나는 `xcrun simctl io booted screenshot x.png` / `adb exec-out screencap -p > x.png`.
  Android 탭은 `adb shell input tap x y`가 된다(release 앱 확인용). adb는 `~/Library/Android/sdk/platform-tools/adb`.
- 에뮬레이터: `Pixel_3a_API_34_extension_level_7_arm64-v8a`. 카카오맵 SDK는 ARM 전용.
- 스토어 스크린샷 규격(2026-12 확인): App Store 필수 iPhone 6.3"(iPhone 17 Pro 1206×2622)·iPad 13"(2064×2752), 6.9"(1320×2868)도 넣는다. 알파 채널 금지.
  Play 휴대전화는 9:16(Pixel 3a에 `adb shell wm size 1080x1920`), 태블릿은 AVD `Tablet10_9x16`. 그래픽 이미지 1024×500 별도 필요.
  갓 부팅한 에뮬레이터는 네트워크가 안 붙어 있을 수 있다 → `adb shell svc wifi enable`.
- iOS 시뮬레이터에 위치 권한 창이 걸려 안 닫히면 화면·녹화가 멈춘다 → `xcrun simctl shutdown <id> && xcrun simctl boot <id>`.

## 구조

- `lib/data/` — `repository.dart`(Supabase RPC, dio) / `sample_repository.dart`(가상 데이터) / `providers.dart`.
  `Env.hasBackend`가 거짓이면 예시 모드로 돌고 화면에 "예시 데이터" 배지가 붙는다.
- `lib/core/config/env.dart` — `--dart-define-from-file`로 들어오는 값. 앱에는 Supabase URL·publishable 키, 카카오 네이티브 앱 키(`KAKAO_NATIVE_APP_KEY`, 공개용)만.
- `lib/core/theme/tokens.dart` — 색·간격·반경·글자 토큰. `app_theme.dart` — Material 테마.
- `lib/core/ui/motion.dart`, `text_anim.dart` — 모션·텍스트 애니메이션(app-polish 스킬 재료).
- `lib/features/*` — home, search(동의어 `synonyms.dart`), category, map(`map_pane.dart`: 카카오맵, 키 없으면 flutter_map 타일 지도 + `clustering.dart`), detail, favorites, settings, location, onboarding.
- `lib/core/ui/bottom_banner.dart` — AdMob 표준 배너(320×50). 탭바 바로 위(네 탭 공용)와 검색·카테고리 목록 아래에만 둔다. 상세(예약 버튼 옆 오클릭)·온보딩에는 넣지 않는다.
  출시 빌드가 아니면 늘 Google 테스트 광고, 출시 빌드를 직접 눌러 볼 땐 `--dart-define=TEST_ADS=true`. 앱 ID는 AndroidManifest(~9025790699)·Info.plist(~1431205858). 테스트는 `test/flutter_test_config.dart`가 끈다. ATT는 요청하지 않는다.
- `lib/app.dart` — go_router. 첫 실행이면 `/onboarding`으로 redirect(`OnboardingGate`, prefs `onboarded.v1`).
- `supabase/migrations/0001~0004`, `supabase/functions/sajima-collect/`(index·eshare·normalize·categorize·plan).
- `tool/` — `verify_api.mjs`(실제 응답 확인), `fill_cron.mjs`(0003 사본 생성), `screens_test.dart`,
  `preview_from_samples.ts`(공유누리 응답 JSON → 미리보기 데이터), `record_flow.sh`(첫 실행 흐름 녹화).
- 카카오맵 플러그인(kakao_maps_flutter 0.2.2)은 플랫폼마다 버그가 다르다: Android는 `fromScreenPoint`, iOS는 `toScreenPoint`가 안 된다.
  `map_pane.dart` 머리 주석에 정리. 인증 실패(키 해시 미등록)면 오류 없이 흰 지도만 나온다 → logcat `MapAuthException(401)`.

## 꼭 지킬 것

- **nagado Supabase 프로젝트에 같이 얹혀 있다.** 사지마 객체는 전부 `sajima_` 접두어(Edge Function은 `sajima-`).
  nagado의 테이블·함수·cron은 절대 수정·삭제하지 않는다. SQL은 여러 번 실행해도 안전하게(`if not exists`, `create or replace`).
- **비밀값**: 공유누리 인증키는 Supabase Secrets `SAJIMA_ESHARE_API_KEY`에만 둔다. 앱·저장소·대화에 붙여 넣지 않는다.
  `config/*.json`, `.env*`, `build/`, 값을 채운 0003은 커밋하지 않는다(gitignore 됨). 비밀값 파일을 읽거나 출력하지 않는다.
- RPC는 anon이 테이블·수집 함수에 직접 접근하지 못하게 되어 있다. 새 RPC도 `security definer` + 파라미터 바인딩, 권한 최소화.
- 사용자에게 보이는 오류는 일반화(`AppException.message`), 상세는 `debugPrint`로만.
- 모르는 값을 지어내지 않는다: 요금 미상은 "요금 확인 필요", 대여 가능 여부는 항상 "기관 확인 필요"(실시간 재고 없음).
- 커밋·푸시는 사용자가 요청할 때만.
- Android 업로드 키: `~/.sajima-keys/sajima-upload.jks` + `android/key.properties`(둘 다 저장소 밖·gitignore). 없으면 release도 디버그 키로 서명.
  카카오 키 해시는 서명 키마다 다르다. 등록된 것: 대표 PC 디버그, 이 맥 디버그(`AmKx+L85…`), 업로드 키(`vvt2kYoM…`), Play 앱 서명 키(`vcFf/C2t…`).
  새 PC에서 디버그 빌드로 지도를 보려면 그 PC의 디버그 키 해시를 추가해야 한다.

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
- 줄이 접힐 수 있는 한글 문장은 `keepAll()`(`core/ui/keep_all.dart`)로 감싼다(단어 중간 줄바꿈 방지). 줄바꿈은 문장 사이에만 `\n`, 문장 안에 박지 않는다(글자 크기마다 달라짐).
  `MessageView`·스낵바·토스트는 이미 적용돼 있다. 테스트에서 이 문구를 찾을 땐 `find.text(keepAll(...))`. 복사되는 `SelectableText`에는 쓰지 않는다.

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
상세 제목(BlurInText, 요약 없이 들어올 때만. 목록에서 오면 끊겨 보여 생략)·"기관 확인 필요"(UnderlineDraw), 지도 개수(FlipText)·로딩(ShimmerText), 검색 개수(CountUpText)·카테고리 제목(SplitLetters),
찜·설정 개수(CountUpText), 스플래시(TypewriterMark "사지마."), 홈 앱바(SplitLetters "사지마.", 스플래시가 걷힌 뒤), 온보딩(WaveText·TypewriterText·UnderlineDraw).

## 테스트 메모

- 위젯 테스트는 `SampleRepository(latency: Duration.zero)` 주입, `OnboardingGate.done`은 기본 true(온보딩 테스트만 false).
- 애니메이션이 있는 화면은 `pumpAndSettle` 대신 `pump(100ms)` 반복. 스낵바가 남으면 마지막에 `pump(3s)`.
- 문구를 바꾸면 `test/widget_test.dart` 기대값도 같이 바꾼다.

## 남은 일 (2026-12-09 기준)

- [x] 공유누리 인증키·서버 배포·첫 수집: 16,194건(무료 12,568, 좌표 16,103)
- [x] 카카오맵 연동, iOS·Android 지도 마커 확인(`record_flow.sh` 둘 다 통과)
- [x] Android 업로드 키 생성·release 서명·카카오 키 해시 등록(release APK로 지도 확인)
- [x] Play 앱 서명 키 SHA-1을 카카오 키 해시로 추가(`vcFf/C2t…`). 위치: Google Play로 보호됨 → Play 스토어 보호 → Play 앱 서명 관리 → 기존 키 SHA-1.
      변환: `echo <SHA1 콜론 포함> | tr -d : | xxd -r -p | base64`
- [x] 지도 인증 실패 흰 화면: 플러그인이 오류를 Dart로 넘기지 않아 앱에서 감지 불가 → 코드 수정 안 함, 키 해시 등록으로 막는다
- [x] 빠른 검색 "카시트"(전국 4건) → "그늘막"(80건). 빔프로젝터 15·고압세척기 13건도 적은 편
- [x] 상세 정보: 보증금·대여 기간·대상·운영 시간은 API 명세에 없음(0%). 늘 비는 줄은 숨기고 한 줄 안내로
- [x] 상세 전환 끊김: 로딩 중 목록 사진 바로 표시, 목록에서 오면 제목 애니메이션 생략
- [x] 스토어 이미지: `store/<기기>/01~05.png`(홍보 문구 포함 업로드용), `store/play_feature_1024x500.png`. 다시 만들기는 `tool/store_marketing.py`
- [x] 앱 소개·개인정보 처리방침: `docs/`(GitHub Pages) → https://alsdud110.github.io/sajima/ , /privacy/
- [x] App Store Connect 앱 생성(Apple ID 6845282667, SKU sajima, 대한민국만, 무료, 4+), 설명·키워드·개인정보 설문(카카오맵 SDK "기타 데이터"만), TestFlight 내부 그룹 "내부"
- [x] iPhone 17 Pro 실기기 지도 탭 튕김: 넓은 색역(P3)에서 마커 PNG가 16비트라 카카오 SDK가 abort → Info.plist `FLTEnableWideGamut=false`, 빌드 1.0.0(2)
- [ ] App Store: 심사 연락처 전화번호, 콘텐츠 권한(예), 스크린샷·실기기 녹화 첨부 후 심사 제출(대표)
- [ ] Play Console: 앱 만들기 선언 체크(대표) → 스토어 등록정보·앱 콘텐츠 설문·내부 테스트 AAB 업로드
- [ ] 배너 광고(2026-12-31 추가) 출시 전: 처리방침 페이지 푸시, App Store 개인정보·연령 등급의 광고 항목, Play 데이터 보안·광고 ID·광고 포함 선언 변경
- [ ] iOS 위치기반서비스 신고 여부 확인

