import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/providers.dart';
import 'features/onboarding/onboarding_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ko_KR');
  final prefs = await SharedPreferences.getInstance();
  OnboardingGate.done = prefs.getBool(OnboardingGate.prefsKey) ?? false;
  runApp(
    ProviderScope(
      // 실패한 요청을 자동 재시도하지 않는다 — 오류 화면의 "다시 시도"로 사용자가 정한다.
      retry: (_, _) => null,
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      child: const SajimaApp(),
    ),
  );
}
