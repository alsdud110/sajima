// 위치 권한을 거부한 사람의 첫 실행 — 권한 거부 안내 → 나중에 → 홈에서 지역 고르기.
// 사용: LOCATION=deny tool/record_flow.sh ios|android <출력.mp4> integration_test/region_flow_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sajima/core/ui/keep_all.dart';
import 'package:sajima/core/widgets/item_card.dart';
import 'package:sajima/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> wait(WidgetTester t, int ms) async {
    for (var i = 0; i < ms ~/ 50; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> tapText(WidgetTester t, String text, {int after = 1200}) async {
    await t.tap(find.text(text).last);
    await wait(t, after);
  }

  Future<void> pickSeoulJunggu(WidgetTester t) async {
    await tapText(t, '서울특별시', after: 1500);
    await t.scrollUntilVisible(find.text('중구'), 200, scrollable: find.byType(Scrollable).last);
    await wait(t, 500);
    await tapText(t, '중구', after: 3000);
  }

  testWidgets('권한 거부 → 나중에 → 홈에서 지역 고르기 → 검색', (t) async {
    await app.main();
    await wait(t, 3500); // 스플래시

    await tapText(t, '다음', after: 2000);
    await tapText(t, '다음', after: 2500);

    // 권한이 없으면 막지 않고 지역을 고르라고 안내한다
    // 스낵바는 900ms 만 떠 있고, 뜨는 시점은 권한 확인 속도(플랫폼)마다 다르다 → 뜰 때까지 짧게 확인
    await t.tap(find.text('현재 위치로 시작'));
    final denied = find.textContaining(keepAll('지역을 직접 골라 주세요')); // 스낵바 문구는 keepAll 처리돼 있다
    for (var i = 0; i < 80 && denied.evaluate().isEmpty; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    expect(denied, findsOneWidget);
    await wait(t, 2500);

    await tapText(t, '나중에 정할게요', after: 3000);
    expect(find.text('어디 근처에서 빌릴까요'), findsOneWidget); // 홈의 지역 설정 카드

    await tapText(t, '지역 고르기', after: 2000);
    await pickSeoulJunggu(t);
    expect(find.text('어디 근처에서 빌릴까요'), findsNothing);
    expect(find.textContaining('중구'), findsWidgets);

    // 고른 지역 기준으로 목록이 나온다
    await t.drag(find.byType(CustomScrollView).first, const Offset(0, -500));
    await wait(t, 1500);
    await t.drag(find.byType(CustomScrollView).first, const Offset(0, 500));
    await wait(t, 1000);
    await tapText(t, '드릴', after: 3000);
    expect(find.byType(ItemRow), findsWidgets);
    await wait(t, 1500);
  });
}
