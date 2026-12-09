import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kakao_maps_flutter/kakao_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/ui/splash.dart';
import 'core/config/env.dart';
import 'data/models.dart';
import 'data/providers.dart';
import 'data/sample_repository.dart';
import 'features/onboarding/onboarding_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ko_KR');
  if (Env.hasKakaoMap) {
    try {
      await KakaoMapsFlutter.init(Env.kakaoNativeAppKey);
    } catch (e) {
      debugPrint('kakao map init failed: $e'); // 지도 화면이 오류 안내를 띄운다
    }
  }
  final prefs = await SharedPreferences.getInstance();
  OnboardingGate.done = prefs.getBool(OnboardingGate.prefsKey) ?? false;
  final preview = Env.preview
      ? [
          for (final j in jsonDecode(await rootBundle.loadString('assets/preview/items.json')) as List)
            ItemDetail.fromJson(j as Map<String, dynamic>),
        ]
      : null;
  SplashGate.play = true;
  runApp(
    ProviderScope(
      // 실패한 요청을 자동 재시도하지 않는다 — 오류 화면의 "다시 시도"로 사용자가 정한다.
      retry: (_, _) => null,
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        if (preview != null) repositoryProvider.overrideWithValue(SampleRepository(items: preview)),
      ],
      child: const SajimaApp(),
    ),
  );
}
