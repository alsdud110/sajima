// 스토어 스크린샷용 화면 순회. 화면마다 "SHOT:이름"을 찍고 멈추면 SHOTS=폴더 tool/record_flow.sh 가 기기 화면을 캡처한다.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sajima/core/ui/bottom_banner.dart';
import 'package:sajima/core/widgets/item_card.dart';
import 'package:sajima/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> wait(WidgetTester t, int ms) async {
    for (var i = 0; i < ms ~/ 50; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
  }

  // 애니메이션이 끝난 뒤 신호를 내고, 캡처하는 동안 화면을 그대로 둔다
  Future<void> shot(WidgetTester t, String name) async {
    print('SHOT:$name'); // ignore: avoid_print
    await wait(t, 2500);
  }

  Future<void> tapText(WidgetTester t, String text, {int after = 1500}) async {
    await t.tap(find.text(text).last);
    await wait(t, after);
  }

  Future<void> back(WidgetTester t) async {
    if (Platform.isIOS) {
      await t.timedDragFrom(const Offset(2, 400), const Offset(320, 0), const Duration(milliseconds: 300));
    } else {
      await t.binding.handlePopRoute();
    }
    await wait(t, 1500);
  }

  testWidgets('스토어 스크린샷', (t) async {
    BottomBanner.enabled = false; // 스크린샷에는 광고를 넣지 않는다
    await app.main();
    await wait(t, 4500);
    await shot(t, '06_onboarding');
    await tapText(t, '다음', after: 1500);
    await tapText(t, '다음', after: 1500);
    await tapText(t, '현재 위치로 시작', after: 9000); // 사진까지 다 뜨게
    await shot(t, '01_home');

    await tapText(t, '드릴', after: 4000);
    await shot(t, '02_search');
    await t.tap(find.byType(ItemRow).first);
    await wait(t, 4000);
    await shot(t, '03_detail');
    await back(t);
    await back(t);

    await tapText(t, '캠핑', after: 4000);
    await shot(t, '05_category');
    await back(t);

    await tapText(t, '지도', after: 7000);
    await shot(t, '04_map');
  });
}
