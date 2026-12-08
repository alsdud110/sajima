import 'package:flutter/material.dart';

/// 앱 카테고리. id 는 서버(sajima_items.category)와 같다.
/// 분류 규칙은 supabase/functions/sajima-collect/categorize.ts 에 있다.
enum AppCategory {
  tools('tools', '공구', Icons.handyman_outlined),
  camping('camping', '캠핑', Icons.park_outlined),
  baby('baby', '육아', Icons.child_friendly_outlined),
  living('living', '생활용품', Icons.cleaning_services_outlined),
  sports('sports', '체육용품', Icons.sports_tennis_outlined),
  digital('digital', '디지털·전자', Icons.videocam_outlined),
  mobility('mobility', '교통수단', Icons.pedal_bike_outlined),
  event('event', '행사용품', Icons.celebration_outlined),
  farm('farm', '농기계', Icons.agriculture_outlined),
  etc('etc', '기타', Icons.category_outlined);

  const AppCategory(this.id, this.label, this.icon);

  final String id;
  final String label;
  final IconData icon;

  static AppCategory of(String? id) =>
      AppCategory.values.firstWhere((c) => c.id == id, orElse: () => AppCategory.etc);
}
