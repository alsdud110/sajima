import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'ui/motion.dart';

/// 외부 링크 열기. http(s)·tel 만 허용한다 (데이터에 섞인 javascript: 등 차단).
Future<bool> openExternal(BuildContext context, String? url) async {
  final uri = url == null ? null : Uri.tryParse(url);
  final ok = uri != null && const {'https', 'http', 'tel'}.contains(uri.scheme);
  if (!ok) {
    _snack(context, '열 수 없는 주소예요');
    return false;
  }
  try {
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) _snack(context, '링크를 열지 못했어요');
    return launched;
  } catch (_) {
    if (context.mounted) _snack(context, '링크를 열지 못했어요');
    return false;
  }
}

/// 카카오맵 길찾기 (웹 링크 — 앱이 있으면 앱으로 열림). 좌표가 없으면 주소 검색.
String? directionsUrl({required String name, double? lat, double? lng, String? address}) {
  if (lat != null && lng != null) {
    return 'https://map.kakao.com/link/to/${Uri.encodeComponent(name.replaceAll(',', ' '))},$lat,$lng';
  }
  if (address != null && address.isNotEmpty) {
    return 'https://map.kakao.com/link/search/${Uri.encodeComponent(address)}';
  }
  return null;
}

String? telUrl(String? phone) {
  if (phone == null) return null;
  final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
  return digits.length >= 8 ? 'tel:$digits' : null;
}

void _snack(BuildContext context, String msg) {
  if (context.mounted) showAppSnack(context, msg);
}
