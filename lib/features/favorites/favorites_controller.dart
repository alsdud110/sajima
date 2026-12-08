import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models.dart';
import '../../data/providers.dart';

const _prefsKey = 'favorites.v1';
const _maxFavorites = 300;

/// 찜 — 로그인 없이 기기에만 저장. 최근에 저장한 것이 앞.
class FavoritesController extends Notifier<List<FavoriteEntry>> {
  @override
  List<FavoriteEntry> build() {
    final raw = ref.read(sharedPrefsProvider).getString(_prefsKey);
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.whereType<Map<String, dynamic>>().map(FavoriteEntry.fromJson).toList();
    } catch (_) {
      return const []; // 손상된 값은 버린다
    }
  }

  void _persist() =>
      ref.read(sharedPrefsProvider).setString(_prefsKey, jsonEncode(state.map((e) => e.toJson()).toList()));

  bool contains(String id) => state.any((e) => e.item.id == id);

  /// 저장했으면 true, 해제했으면 false.
  bool toggle(RentalItem item) {
    if (contains(item.id)) {
      remove(item.id);
      return false;
    }
    final entry = FavoriteEntry(item: item.copyWith(distanceM: null), savedAt: DateTime.now().toUtc().toIso8601String());
    state = [entry, ...state].take(_maxFavorites).toList();
    _persist();
    return true;
  }

  void remove(String id) {
    state = state.where((e) => e.item.id != id).toList();
    _persist();
  }

  void restore(FavoriteEntry entry, int index) {
    final list = [...state]..insert(index.clamp(0, state.length), entry);
    state = list;
    _persist();
  }
}

final favoritesProvider = NotifierProvider<FavoritesController, List<FavoriteEntry>>(FavoritesController.new);

final isFavoriteProvider = Provider.family<bool, String>(
  (ref, id) => ref.watch(favoritesProvider).any((e) => e.item.id == id),
);
