#!/bin/zsh
# 첫 실행 흐름을 녹화한다. 사용: [LOCATION=deny] tool/record_flow.sh [ios|android] [출력.mp4] [테스트 파일]
# ios = 켜진 iOS 시뮬레이터, android = 켜진 Android 에뮬레이터. 위치는 서울시청.
# 권한은 미리 허용, LOCATION=deny 면 미리 거부(권한 창 없이 거부 상태로 시작).
# SHOTS=폴더 면 테스트가 찍는 "SHOT:이름" 때마다 기기 화면을 폴더/이름.png 로 캡처(스토어 스크린샷).
set -e -o pipefail
cd "$(dirname "$0")/.."
OS=${1:-ios}
OUT=${2:-build/flow_$OS.mp4}
TEST=${3:-integration_test/full_flow_test.dart}
APP=com.sajima.app
DEFINES=--dart-define-from-file=config/app.json
mkdir -p "$(dirname "$OUT")"
[[ -n $SHOTS ]] && mkdir -p "$SHOTS"
# 테스트 출력을 그대로 흘리면서 SHOT: 줄에서 캡처
shots() { while IFS= read -r L; do print -r -- "$L"
  [[ -n $SHOTS && $L =~ 'SHOT:([0-9a-z_]+)' ]] && capture "$SHOTS/$match[1].png"; done; }

if [[ $OS == android ]]; then
  ADB=${ADB:-~/Library/Android/sdk/platform-tools/adb}
  DEV=$($ADB devices | awk '/emulator-[0-9]+\tdevice/{print $1; exit}')
  $ADB -s $DEV uninstall $APP >/dev/null 2>&1 || true
  if [[ -n $SHOTS ]]; then  # 깨끗한 상태 표시줄(데모 모드)
    $ADB -s $DEV shell settings put global sysui_demo_allowed 1
    for C in "enter" "clock -e hhmm 0941" "battery -e level 100 -e plugged false" "network -e wifi show -e level 4 -e mobile hide" "notifications -e visible false"; do
      $ADB -s $DEV shell am broadcast -a com.android.systemui.demo -e command ${=C} >/dev/null; done
  fi
  $ADB -s $DEV emu geo fix 126.9780 37.5665 >/dev/null
  flutter build apk --debug $DEFINES >/dev/null
  $ADB -s $DEV install -r build/app/outputs/flutter-apk/app-debug.apk >/dev/null
  for P in ACCESS_FINE_LOCATION ACCESS_COARSE_LOCATION; do
    if [[ $LOCATION == deny ]]; then  # user-fixed: 다시 묻지 않는 거부
      $ADB -s $DEV shell pm revoke $APP android.permission.$P
      $ADB -s $DEV shell pm set-permission-flags $APP android.permission.$P user-fixed
    else
      $ADB -s $DEV shell pm grant $APP android.permission.$P
    fi
  done
  # screenrecord 는 3분 제한이라 빌드가 끝나 앱이 뜬 뒤에 녹화를 시작한다
  ( until $ADB -s $DEV shell pidof $APP >/dev/null 2>&1; do sleep 0.2; done
    exec $ADB -s $DEV shell screenrecord --bit-rate 6000000 /sdcard/flow.mp4 ) & REC=$!
  capture() { $ADB -s $DEV exec-out screencap -p > "$1"; }
  flutter test $TEST -d $DEV $DEFINES | shots || STATUS=$?
  $ADB -s $DEV shell pkill -INT screenrecord || true  # 기기 쪽에서 끝내야 파일이 온전히 닫힌다
  wait $REC 2>/dev/null || true
  sleep 2
  $ADB -s $DEV pull /sdcard/flow.mp4 "$OUT" >/dev/null
else
  DEV=${DEV:-$(xcrun simctl list devices booted | grep -oE '[0-9A-F-]{36}' | head -1)}
  [[ -n $SHOTS ]] && xcrun simctl status_bar "$DEV" override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3
  xcrun simctl uninstall "$DEV" $APP || true                # 첫 실행 상태로
  xcrun simctl location "$DEV" set 37.5665,126.9780          # 서울시청
  flutter build ios --simulator --debug $DEFINES >/dev/null
  xcrun simctl install "$DEV" build/ios/iphonesimulator/Runner.app  # 권한은 설치된 앱에만 줄 수 있다
  xcrun simctl privacy "$DEV" ${${LOCATION:-grant}/deny/revoke} location $APP  # 권한 창 없이 진행
  xcrun simctl io "$DEV" recordVideo --codec=h264 --force "$OUT" & REC=$!
  sleep 1
  capture() { xcrun simctl io "$DEV" screenshot "$1" >/dev/null 2>&1; }
  flutter test $TEST -d "$DEV" $DEFINES | shots || STATUS=$?
  kill -INT $REC; wait $REC 2>/dev/null || true
fi
echo "녹화: $OUT"
exit ${STATUS:-0}
