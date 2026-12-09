#!/bin/zsh
# 첫 실행 흐름을 녹화한다. 사용: [LOCATION=deny] tool/record_flow.sh [ios|android] [출력.mp4] [테스트 파일]
# ios = 켜진 iOS 시뮬레이터, android = 켜진 Android 에뮬레이터. 위치는 서울시청.
# 권한은 미리 허용, LOCATION=deny 면 미리 거부(권한 창 없이 거부 상태로 시작).
set -e
cd "$(dirname "$0")/.."
OS=${1:-ios}
OUT=${2:-build/flow_$OS.mp4}
TEST=${3:-integration_test/full_flow_test.dart}
APP=com.sajima.app
DEFINES=--dart-define-from-file=config/app.json
mkdir -p "$(dirname "$OUT")"

if [[ $OS == android ]]; then
  ADB=${ADB:-~/Library/Android/sdk/platform-tools/adb}
  DEV=$($ADB devices | awk '/emulator-[0-9]+\tdevice/{print $1; exit}')
  $ADB -s $DEV uninstall $APP >/dev/null 2>&1 || true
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
  flutter test $TEST -d $DEV $DEFINES || STATUS=$?
  $ADB -s $DEV shell pkill -INT screenrecord || true  # 기기 쪽에서 끝내야 파일이 온전히 닫힌다
  wait $REC 2>/dev/null || true
  sleep 2
  $ADB -s $DEV pull /sdcard/flow.mp4 "$OUT" >/dev/null
else
  DEV=$(xcrun simctl list devices booted | grep -oE '[0-9A-F-]{36}' | head -1)
  xcrun simctl uninstall "$DEV" $APP || true                # 첫 실행 상태로
  xcrun simctl location "$DEV" set 37.5665,126.9780          # 서울시청
  flutter build ios --simulator --debug $DEFINES >/dev/null
  xcrun simctl install "$DEV" build/ios/iphonesimulator/Runner.app  # 권한은 설치된 앱에만 줄 수 있다
  xcrun simctl privacy "$DEV" ${${LOCATION:-grant}/deny/revoke} location $APP  # 권한 창 없이 진행
  xcrun simctl io "$DEV" recordVideo --codec=h264 --force "$OUT" & REC=$!
  sleep 1
  flutter test $TEST -d "$DEV" $DEFINES || STATUS=$?
  kill -INT $REC; wait $REC 2>/dev/null || true
fi
echo "녹화: $OUT"
exit ${STATUS:-0}
