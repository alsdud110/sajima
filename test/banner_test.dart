import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sajima/core/ui/bottom_banner.dart';

void main() {
  test('플랫폼마다 제 광고 단위를 쓰고, 출시 빌드가 아니면 테스트 광고를 쓴다', () {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(bannerUnitId(test: false), 'ca-app-pub-7446781962805745/4412592419');
    expect(bannerUnitId(), startsWith('ca-app-pub-3940256099942544/'));
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(bannerUnitId(test: false), 'ca-app-pub-7446781962805745/2716367362');
    expect(bannerUnitId(), startsWith('ca-app-pub-3940256099942544/'));
  });
}
