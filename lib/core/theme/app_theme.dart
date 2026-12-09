import 'package:flutter/material.dart';

import 'tokens.dart';

const _font = 'Pretendard';

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    onPrimary: Colors.white,
    secondary: AppColors.accent,
    onSecondary: AppColors.text,
    surface: AppColors.surface,
    onSurface: AppColors.text,
    error: AppColors.danger,
  );

  TextStyle t(double size, FontWeight w, {double height = 1.4, Color color = AppColors.text, double ls = 0}) =>
      TextStyle(fontFamily: _font, fontSize: size, fontWeight: w, height: height, color: color, letterSpacing: ls);

  final text = TextTheme(
    // 굵기는 400·500·600 만. 위계는 크기와 색으로. 큰 글자만 자간을 좁힌다.
    displaySmall: t(32, FontWeight.w600, height: 1.22, ls: -0.8),
    headlineSmall: t(24, FontWeight.w600, height: 1.3, ls: -0.4),
    titleLarge: t(20, FontWeight.w600, height: 1.35, ls: -0.2),
    titleMedium: t(17, FontWeight.w600, height: 1.4),
    titleSmall: t(15, FontWeight.w500, height: 1.4),
    bodyLarge: t(16, FontWeight.w400, height: 1.55),
    bodyMedium: t(15, FontWeight.w400, height: 1.55),
    bodySmall: t(13, FontWeight.w400, height: 1.5, color: AppColors.textSub),
    labelLarge: t(15, FontWeight.w600),
    labelMedium: t(13, FontWeight.w500),
    labelSmall: t(12, FontWeight.w500, color: AppColors.textSub),
  );

  return ThemeData(
    useMaterial3: true,
    fontFamily: _font,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.bg,
    textTheme: text,
    splashFactory: InkRipple.splashFactory,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.bg,
      surfaceTintColor: Colors.transparent,
      foregroundColor: AppColors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleMedium,
    ),
    dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 1, space: 1),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppColors.primary,
      indicatorShape: const StadiumBorder(),
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => t(12, s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
            color: s.contains(WidgetState.selected) ? AppColors.primary : AppColors.textMuted),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(color: s.contains(WidgetState.selected) ? Colors.white : AppColors.textMuted),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 52),
        textStyle: text.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.field)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.text,
        minimumSize: const Size(0, 48),
        side: const BorderSide(color: AppColors.lineStrong),
        textStyle: text.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.field)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppColors.primary, textStyle: text.labelMedium),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      hintStyle: t(16, FontWeight.w400, color: AppColors.textMuted),
      contentPadding: const EdgeInsets.symmetric(horizontal: Gap.l, vertical: Gap.m),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.field),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.field),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.field),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.text,
      side: const BorderSide(color: AppColors.line),
      // M3 칩은 secondaryLabelStyle을 무시한다. 선택 시 흰 글자는 상태별 색으로 지정.
      labelStyle: text.labelMedium?.copyWith(
        color: WidgetStateColor.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : AppColors.text),
      ),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: Gap.xs),
      showCheckmark: false,
    ),
    // 스낵바·토스트·팝업·바텀시트는 core/ui/motion.dart 의 것만 쓴다.
  );
}
