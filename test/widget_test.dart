import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sajima/core/ui/bottom_banner.dart';
import 'package:sajima/app.dart';
import 'package:sajima/core/ui/keep_all.dart';
import 'package:sajima/data/models.dart';
import 'package:sajima/data/providers.dart';
import 'package:sajima/data/sample_repository.dart';
import 'package:sajima/core/widgets/item_card.dart';
import 'package:sajima/features/favorites/favorites_controller.dart';
import 'package:sajima/features/home/recent_items.dart';
import 'package:sajima/features/onboarding/onboarding_screen.dart';
import 'package:sajima/features/search/synonyms.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _pump(WidgetTester tester, {Map<String, Object> prefs = const {}}) async {
  tester.view.physicalSize = const Size(1170, 5000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  appRouter.go('/');
  SharedPreferences.setMockInitialValues(prefs);
  final sp = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      sharedPrefsProvider.overrideWithValue(sp),
      repositoryProvider.overrideWithValue(SampleRepository(latency: Duration.zero)),
    ],
  );
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const SajimaApp()));
  await tester.pump();
  addTearDown(container.dispose);
  return container;
}

void main() {
  setUpAll(() => initializeDateFormatting('ko_KR'));

  testWidgets('홈: 슬로건·검색창·카테고리·예시 배지·지역 설정 안내', (tester) async {
    await _pump(tester);
    expect(find.text('사지 말고,'), findsOneWidget); // 슬로건은 줄마다 따로 등장
    expect(find.text('빌려'), findsOneWidget); // 형광펜 단어
    expect(find.text('무엇을 빌릴까요'), findsOneWidget); // 검색창 예시어 첫 단어
    expect(find.text('공구'), findsWidgets);
    expect(find.text('농기계'), findsOneWidget);
    expect(find.text('예시 데이터'), findsWidgets);
    expect(find.text('어디 근처에서 빌릴까요'), findsOneWidget); // 위치 미설정
    expect(find.text('홈'), findsOneWidget);
    expect(find.text('지도'), findsOneWidget);
    expect(find.text('찜'), findsOneWidget);
    expect(find.text('설정'), findsOneWidget);
  });

  testWidgets('지역이 저장돼 있으면 주변 무료 대여가 보인다', (tester) async {
    await _pump(tester, prefs: {
      'origin.v1': '{"lat":37.5665,"lng":126.978,"label":"중구","source":"region","sido":"서울특별시","sigungu":"중구"}',
    });
    await tester.pumpAndSettle();
    expect(find.text('중구 주변 무료 대여'), findsOneWidget);
    expect(find.text('무료'), findsWidgets);
  });

  testWidgets('검색: 드릴 → 동의어 안내와 결과', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('드릴').first); // 자주 찾는 검색어
    await tester.pumpAndSettle();
    expect(find.textContaining(keepAll('도 함께 찾았어요')), findsOneWidget);
    expect(find.textContaining('드릴'), findsWidgets);
  });

  testWidgets('검색 결과를 열면 홈에 최근 본 물품으로 남는다', (tester) async {
    final c = await _pump(tester);
    expect(find.text('최근 본 물품'), findsNothing);
    await tester.tap(find.text('드릴').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ItemRow).first);
    await tester.pump();
    final first = c.read(recentItemsProvider).single;
    final sp = await SharedPreferences.getInstance();
    expect(sp.getString('recent_items.v1'), contains(first.id));
    appRouter.go('/');
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('최근 본 물품'), findsOneWidget);
    await tester.tap(find.text('지우기'));
    await tester.pump();
    expect(find.text('최근 본 물품'), findsNothing);
    expect(sp.getString('recent_items.v1'), isNull);
  });

  testWidgets('끝까지 스크롤해도 늘어나거나 튕기지 않는다', (tester) async {
    await _pump(tester);
    await tester.pumpAndSettle();
    expect(find.byType(StretchingOverscrollIndicator), findsNothing);
    final context = tester.element(find.byType(CustomScrollView));
    expect(ScrollConfiguration.of(context).getScrollPhysics(context), isA<ClampingScrollPhysics>());
  });

  testWidgets('배너: 탭바 바로 위와 검색 목록에만 있고, 검색 전·결과 없음·상세에는 없다', (tester) async {
    await _pump(tester);
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(BottomBanner)).bottom, tester.getRect(find.byType(NavigationBar)).top);

    for (final (path, count) in [('/search', 0), ('/search?q=드릴', 1), ('/search?q=없는물건없음', 0)]) {
      appRouter.go('/');
      await tester.pumpAndSettle();
      appRouter.push(Uri.encodeFull(path));
      await tester.pumpAndSettle();
      expect(find.byType(BottomBanner), findsNWidgets(count), reason: path);
    }
    appRouter.go('/');
    await tester.pumpAndSettle();
    appRouter.push(Uri.encodeFull('/search?q=드릴'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ItemRow).first);
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(BottomBanner), findsNothing);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('검색 결과 없음 상태', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('무엇을 빌릴까요'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '플라밍고');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text(keepAll('‘플라밍고’에 맞는 물품이 없어요')), findsOneWidget);
  });

  testWidgets('상세: 대여 가능 여부는 기관 확인 필요, 찜하면 찜 목록에 저장', (tester) async {
    final c = await _pump(tester);
    final item = (await tester.runAsync(() => SampleRepository(latency: Duration.zero).search(const SearchRequest(limit: 1))))!.items.first;
    appRouter.push('/item/${item.id}', extra: item);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('기관 확인 필요'), findsOneWidget);
    expect(find.text('출처 공유누리(행정안전부)'), findsOneWidget);
    expect(find.text('대여료'), findsOneWidget); // 대여 꼬리표
    await tester.tap(find.byTooltip('찜하기'));
    await tester.pump();
    expect(c.read(favoritesProvider).map((e) => e.item.id), contains(item.id));
    final sp = await SharedPreferences.getInstance();
    expect(sp.getString('favorites.v1'), contains(item.id));
    await tester.pump(const Duration(seconds: 3)); // 스낵바 닫힘

    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String?;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await tester.tap(find.text('주소 복사'));
    await tester.pump();
    expect(copied, isNotEmpty);
    expect(find.text(keepAll('주소를 복사했어요')), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  test('자주 찾는 검색어: 드릴 다음에 철 물품, 중복 없음', () {
    expect(popularSearches(DateTime(2026, 12)).take(3), ['드릴', '제설', '눈삽']);
    expect(popularSearches(DateTime(2026, 7)).take(4), ['드릴', '그늘막', '구명조끼', '파라솔']);
    for (final m in [1, 4, 7, 10]) {
      final w = popularSearches(DateTime(2026, m));
      expect(w.toSet().length, w.length);
    }
  });

  testWidgets('첫 실행이면 온보딩 3장 → 나중에 정하기로 홈', (tester) async {
    OnboardingGate.done = false;
    addTearDown(() => OnboardingGate.done = true);
    await _pump(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('건너뛰기'), findsOneWidget);
    await tester.tap(find.text('다음'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('기관에 확인해요'), findsOneWidget);
    await tester.tap(find.text('다음'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.text('나중에 정할게요'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(OnboardingGate.done, isTrue);
    final sp = await SharedPreferences.getInstance();
    expect(sp.getBool(OnboardingGate.prefsKey), isTrue);
    expect(find.text('사지 말고,'), findsOneWidget); // 홈 도착
    await tester.pump(const Duration(seconds: 3)); // 스낵바 닫힘
  });
}
