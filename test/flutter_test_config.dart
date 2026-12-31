import 'dart:async';

import 'package:sajima/core/ui/bottom_banner.dart';

/// 테스트에는 광고 플러그인이 없으므로 배너를 끈다.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  BottomBanner.enabled = false;
  await testMain();
}
