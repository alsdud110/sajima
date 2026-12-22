import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models.dart';
import '../../data/providers.dart';

const _prefsKey = 'recent_items.v1';
const _max = 10;

/// 최근 본 물품 (기기에만 저장, 최근 것이 앞, 최대 10개)
class RecentItems extends Notifier<List<RentalItem>> {
  @override
  List<RentalItem> build() {
    final raw = ref.read(sharedPrefsProvider).getString(_prefsKey);
    if (raw == null) return const [];
    try {
      return (jsonDecode(raw) as List<dynamic>).whereType<Map<String, dynamic>>().map(RentalItem.fromJson).toList();
    } catch (_) {
      return const []; // 손상된 값은 버린다
    }
  }

  void add(RentalItem item) {
    // 거리는 그때 위치 기준이라 저장하지 않는다
    state = [item.copyWith(distanceM: null), ...state.where((e) => e.id != item.id)].take(_max).toList();
    ref.read(sharedPrefsProvider).setString(_prefsKey, jsonEncode(state.map((e) => e.toJson()).toList()));
  }

  void clear() {
    state = const [];
    ref.read(sharedPrefsProvider).remove(_prefsKey);
  }
}

final recentItemsProvider = NotifierProvider<RecentItems, List<RentalItem>>(RecentItems.new);
