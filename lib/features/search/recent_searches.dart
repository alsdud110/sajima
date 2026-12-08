import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';

const _prefsKey = 'recent_searches.v1';

/// 최근 검색어 (기기에만 저장, 최대 8개)
class RecentSearches extends Notifier<List<String>> {
  @override
  List<String> build() => ref.read(sharedPrefsProvider).getStringList(_prefsKey) ?? const [];

  void add(String q) {
    final v = q.trim();
    if (v.isEmpty || v.length > 30) return;
    state = [v, ...state.where((e) => e != v)].take(8).toList();
    ref.read(sharedPrefsProvider).setStringList(_prefsKey, state);
  }

  void clear() {
    state = const [];
    ref.read(sharedPrefsProvider).remove(_prefsKey);
  }
}

final recentSearchesProvider = NotifierProvider<RecentSearches, List<String>>(RecentSearches.new);
