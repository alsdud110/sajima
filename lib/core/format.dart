import 'dart:math' as math;

import 'package:intl/intl.dart';

final _won = NumberFormat('#,###', 'ko_KR');

String formatDistance(double? meters) {
  if (meters == null) return '';
  if (meters < 50) return '50m 이내'; // 지역 중심 좌표와 겹치면 0m 로 보이지 않게
  if (meters < 1000) return '${(meters / 10).round() * 10}m';
  final km = meters / 1000;
  return km < 10 ? '${km.toStringAsFixed(1)}km' : '${km.round()}km';
}

/// 대여료 표시. 모르는 값을 0원으로 바꾸지 않는다.
String formatFee({required bool? isFree, required int? fee}) {
  if (isFree == true) return '무료';
  if (fee != null && fee > 0) return '${_won.format(fee)}원';
  if (isFree == false) return '유료 · 요금 문의';
  return '요금 확인 필요';
}

String formatWon(int v) => '${_won.format(v)}원';

/// '2026-12-08T03:10:00Z' → '12월 8일 12:10' (기기 현지 시각)
String formatSyncedAt(String? iso) {
  if (iso == null) return '아직 없음';
  final d = DateTime.tryParse(iso)?.toLocal();
  if (d == null) return '알 수 없음';
  return DateFormat('M월 d일 HH:mm', 'ko_KR').format(d);
}

String formatDate(String? isoDate) {
  if (isoDate == null) return '';
  final d = DateTime.tryParse(isoDate);
  return d == null ? isoDate : DateFormat('yyyy.MM.dd').format(d);
}

/// 두 좌표 사이 거리(m), 하버사인.
double distanceMeters(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371000.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.sin(dLng / 2) * math.sin(dLng / 2);
  return 2 * r * math.asin(math.min(1, math.sqrt(a)));
}
