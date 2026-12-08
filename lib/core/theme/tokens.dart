import 'package:flutter/material.dart';

/// 디자인 토큰. 화면 코드에 색·간격 리터럴을 쓰지 않는다.
///
/// 방향: 주민센터 대여 장부와 물품 꼬리표 — 연녹 종이 바탕, 가는 선, 녹색 잉크,
/// 라임 형광펜은 "무료"와 헤드라인 한 단어에만.
abstract final class AppColors {
  static const bg = Color(0xFFF8F9F5);
  static const surface = Color(0xFFFFFFFF);
  static const primary = Color(0xFF287A50);
  static const primaryDark = Color(0xFF1D5C3C);
  static const primarySoft = Color(0xFFE4F0E8);
  static const accent = Color(0xFFD8F36A);
  static const accentSoft = Color(0xFFF1FAD0);
  static const text = Color(0xFF18221C);
  static const textSub = Color(0xFF55625A);
  static const textMuted = Color(0xFF7D8982);
  static const line = Color(0xFFE5E9E2);
  static const lineStrong = Color(0xFFD3D9CF);
  static const skeleton = Color(0xFFEDF0EA);
  static const tile = Color(0xFFEEF1EA); // 플레이스홀더·아이콘 바탕 (단일 중립색)
  static const warn = Color(0xFFA34B17); // 흰 바탕 AA 대비
  static const warnSoft = Color(0xFFFBEEE4);
  static const danger = Color(0xFFC0392B);

  // app-polish motion.dart / text_anim.dart 가 쓰는 이름
  static const ink = text;
  static const card = surface;
}

/// 간격 — 4의 배수만.
abstract final class Gap {
  static const xxs = 2.0; // 작은 컨트롤 안 미세 조정용
  static const xs = 4.0;
  static const s = 8.0;
  static const m = 12.0;
  static const l = 16.0;
  static const xl = 20.0;
  static const xxl = 28.0;
  static const xxxl = 40.0;
  static const page = 20.0; // 화면 좌우 여백
}

/// app-polish 재료와 맞춘 별칭.
abstract final class AppSpace {
  static const lg = Gap.l;
  static const xl = 24.0;
}

abstract final class Radii {
  static const card = 16.0;
  static const chip = 999.0;
  static const field = 12.0;
  static const small = 8.0;
}

/// 숫자는 고정폭으로 (거리·요금·건수가 흔들리지 않게).
const tabular = [FontFeature.tabularFigures()];

/// app-polish 재료가 쓰는 글자 스타일. 화면에서는 Theme.textTheme 을 우선 쓴다.
abstract final class AppText {
  static const _f = 'Pretendard';
  static const label = TextStyle(fontFamily: _f, fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.text, height: 1.4);
  static const headline =
      TextStyle(fontFamily: _f, fontSize: 30, fontWeight: FontWeight.w600, color: AppColors.text, height: 1.25, letterSpacing: -0.6);
  static const caption = TextStyle(fontFamily: _f, fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.textSub, height: 1.45);
}
