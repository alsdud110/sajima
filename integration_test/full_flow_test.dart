// 첫 실행부터 주요 화면까지 한 바퀴 — 시뮬레이터 녹화용 자동 조작.
// 사용: tool/record_flow.sh (앱 삭제·위치 권한·녹화까지 처리)
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sajima/core/widgets/item_card.dart';
import 'package:sajima/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // 사람이 보는 속도로 기다린다 (pumpAndSettle은 반복 애니메이션에서 끝나지 않는다).
  Future<void> wait(WidgetTester t, int ms) async {
    for (var i = 0; i < ms ~/ 50; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> tapText(WidgetTester t, String text, {int after = 1200}) async {
    await t.tap(find.text(text).last);
    await wait(t, after);
  }

  // iOS는 가장자리 스와이프, Android는 시스템 뒤로 가기
  Future<void> back(WidgetTester t, {int after = 1200}) async {
    if (Platform.isIOS) {
      await t.timedDragFrom(const Offset(2, 400), const Offset(320, 0), const Duration(milliseconds: 300));
    } else {
      await t.binding.handlePopRoute();
    }
    await wait(t, after);
  }

  testWidgets('첫 실행 → 온보딩 → 현재 위치 → 홈·검색·상세·지도·찜·설정', (t) async {
    await app.main();
    await wait(t, 3500); // 스플래시

    await tapText(t, '다음', after: 2000);
    await tapText(t, '다음', after: 2500);
    await tapText(t, '현재 위치로 시작', after: 4000);
    expect(find.text('홈'), findsWidgets);

    // 홈 둘러보기
    await t.drag(find.byType(CustomScrollView).first, const Offset(0, -500));
    await wait(t, 1500);
    await t.drag(find.byType(CustomScrollView).first, const Offset(0, 500));
    await wait(t, 1000);

    // 카테고리
    await tapText(t, '캠핑', after: 3000);
    await back(t);

    // 검색 → 상세 → 찜
    await tapText(t, '드릴', after: 3000);
    await t.tap(find.byType(ItemRow).first);
    await wait(t, 3000);
    await t.drag(find.byType(Scrollable).first, const Offset(0, -400));
    await wait(t, 1500);
    await t.tap(find.byTooltip('찜하기'));
    await wait(t, 2000);
    await back(t, after: 1000);
    await back(t);

    // 탭들
    await tapText(t, '지도', after: 5000);
    await tapText(t, '찜', after: 2500);
    await tapText(t, '설정', after: 2500);
    await tapText(t, '홈', after: 1500);

    // 위에서 연 드릴이 홈에 최근 본 물품으로 남는다
    await t.ensureVisible(find.text('최근 본 물품'));
    await wait(t, 2500);
    expect(find.text('최근 본 물품'), findsOneWidget);
  });
}
