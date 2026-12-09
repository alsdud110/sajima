import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sajima/app.dart';
import 'package:sajima/data/providers.dart';
import 'package:sajima/data/sample_repository.dart';
import 'package:sajima/features/detail/detail_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => initializeDateFormatting('ko_KR'));
  // go_router가 전환 없는 페이지로 떨어지면 iOS 스와이프 뒤로 가기가 사라진다(app.dart _page).
  testWidgets('iOS: 상세에서 왼쪽 가장자리를 쓸면 뒤로 간다', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final sp = await SharedPreferences.getInstance();
    final c = ProviderContainer(overrides: [
      sharedPrefsProvider.overrideWithValue(sp),
      repositoryProvider.overrideWithValue(SampleRepository(latency: Duration.zero)),
    ]);
    addTearDown(c.dispose);
    appRouter.go('/');
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const SajimaApp()));
    await tester.pump();
    appRouter.push('/item/00000000-0000-4000-8000-000000000001');
    for (var i = 0; i < 20; i++) { await tester.pump(const Duration(milliseconds: 100)); }
    expect(find.byType(DetailScreen), findsOneWidget);
    final g = await tester.startGesture(const Offset(5, 400));
    for (var i = 0; i < 10; i++) { await g.moveBy(const Offset(30, 0)); await tester.pump(const Duration(milliseconds: 16)); }
    await g.up();
    for (var i = 0; i < 20; i++) { await tester.pump(const Duration(milliseconds: 100)); }
    expect(find.byType(DetailScreen), findsNothing);
    debugDefaultTargetPlatformOverride = null;
  });
}
