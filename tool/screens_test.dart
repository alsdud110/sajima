// 화면 확인용 스크린샷 (예시 데이터 모드). 지도 타일은 네트워크가 필요해 비어 보인다.
// 실행: flutter test tool/screens_test.dart  → build/screens/*.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sajima/app.dart';
import 'package:sajima/data/models.dart';
import 'package:sajima/data/providers.dart';
import 'package:sajima/data/sample_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _loadFonts() async {
  final pretendard = FontLoader('Pretendard');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    pretendard.addFont(rootBundle.load('assets/fonts/Pretendard-$w.otf'));
  }
  await pretendard.load();
  final icons = FontLoader('MaterialIcons');
  final sdk = Platform.environment['FLUTTER_ROOT'] ?? 'C:/flutter';
  icons.addFont(Future.value(ByteData.sublistView(
      File('$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf').readAsBytesSync())));
  await icons.load();
}

Future<void> _shot(WidgetTester tester, String name) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  final boundary = tester.binding.rootElement!.renderObject!.debugLayer!;
  final image = await tester.runAsync(() async {
    final scene = (boundary as OffsetLayer);
    final img = await scene.toImage(Offset.zero & tester.view.physicalSize / tester.view.devicePixelRatio,
        pixelRatio: tester.view.devicePixelRatio);
    return img.toByteData(format: ui.ImageByteFormat.png);
  });
  Directory('build/screens').createSync(recursive: true);
  File('build/screens/$name.png').writeAsBytesSync(image!.buffer.asUint8List());
}

void main() {
  testWidgets('screens', (tester) async {
    await tester.runAsync(_loadFonts);
    await initializeDateFormatting('ko_KR');
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({
      'origin.v1': '{"lat":37.5665,"lng":126.978,"label":"중구","source":"region","sido":"서울특별시","sigungu":"중구"}',
    });
    final sp = await SharedPreferences.getInstance();
    final container = ProviderContainer(retry: (_, _) => null, overrides: [
      sharedPrefsProvider.overrideWithValue(sp),
      repositoryProvider.overrideWithValue(SampleRepository(latency: Duration.zero)),
    ]);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const SajimaApp()));
    await _shot(tester, '1_home');

    appRouter.push('/search?q=드릴');
    await _shot(tester, '2_search');

    final item = (await tester.runAsync(
            () => SampleRepository(latency: Duration.zero).search(SearchRequest(terms: ['텐트'], limit: 1))))!
        .items
        .first;
    appRouter.push('/item/${item.id}', extra: item);
    await _shot(tester, '3_detail');

    appRouter.go('/favorites');
    await _shot(tester, '4_favorites_empty');
    appRouter.go('/settings');
    await _shot(tester, '5_settings');
    appRouter.push('/category/baby');
    await _shot(tester, '6_category');
    container.dispose();
  });
}
