import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../core/config/env.dart';
import 'models.dart';

/// 사용자에게 보여 줄 수 있는 일반화된 오류. 내부 정보(URL·SQL·스택)는 담지 않는다.
class AppException implements Exception {
  const AppException(this.message, {this.offline = false});
  final String message;
  final bool offline;
  @override
  String toString() => message;
}

abstract interface class RentalRepository {
  /// 예시 데이터 모드 여부 (화면에 배지를 띄운다)
  bool get isSample;
  Future<SearchPage> search(SearchRequest req);
  Future<List<MapPlace>> mapPlaces(GeoBounds b, {List<String> terms, String? category, bool freeOnly});
  Future<List<RentalItem>> placeItems(String placeKey, {List<String> terms, String? category, bool freeOnly});
  Future<ItemDetail?> detail(String id);
  Future<List<Region>> regions();
  Future<DataStatus> status();
}

/// Supabase PostgREST RPC 호출 (anon/publishable 키만 사용).
class SupabaseRepository implements RentalRepository {
  SupabaseRepository({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: '${Env.supabaseUrl}/rest/v1/rpc/',
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 20),
              headers: {
                'apikey': Env.supabaseAnonKey,
                'Authorization': 'Bearer ${Env.supabaseAnonKey}',
                'Content-Type': 'application/json',
              },
            ));

  final Dio _dio;

  @override
  bool get isSample => false;

  Future<dynamic> _rpc(String fn, Map<String, dynamic> body) async {
    try {
      final res = await _dio.post<dynamic>(fn, data: body);
      return res.data;
    } on DioException catch (e) {
      // 상세 원인은 디버그 로그에만. 키·응답 본문은 남기지 않는다.
      debugPrint('rpc $fn failed: ${e.type} ${e.response?.statusCode}');
      final offline = e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout;
      throw AppException(
        offline ? '인터넷 연결을 확인해 주세요' : '정보를 불러오지 못했어요.\n잠시 후 다시 시도해 주세요',
        offline: offline,
      );
    }
  }

  List<Map<String, dynamic>> _rows(dynamic data) =>
      data is List ? data.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList() : const [];

  @override
  Future<SearchPage> search(SearchRequest req) async {
    final rows = _rows(await _rpc('sajima_search_items', req.toRpc()));
    final total = rows.isEmpty ? 0 : (rows.first['total_count'] as num?)?.toInt() ?? rows.length;
    return SearchPage(items: rows.map(RentalItem.fromJson).toList(), totalCount: total);
  }

  @override
  Future<List<MapPlace>> mapPlaces(GeoBounds b, {List<String> terms = const [], String? category, bool freeOnly = false}) async {
    final rows = _rows(await _rpc('sajima_map_places', {
      'p_min_lat': b.south,
      'p_min_lng': b.west,
      'p_max_lat': b.north,
      'p_max_lng': b.east,
      'p_terms': terms.isEmpty ? null : terms,
      'p_category': category,
      'p_free_only': freeOnly,
    }));
    return rows.map(MapPlace.fromJson).toList();
  }

  @override
  Future<List<RentalItem>> placeItems(String placeKey,
      {List<String> terms = const [], String? category, bool freeOnly = false}) async {
    final rows = _rows(await _rpc('sajima_place_items', {
      'p_place_key': placeKey,
      'p_terms': terms.isEmpty ? null : terms,
      'p_category': category,
      'p_free_only': freeOnly,
    }));
    return rows.map(RentalItem.fromJson).toList();
  }

  @override
  Future<ItemDetail?> detail(String id) async {
    if (!RegExp(r'^[0-9a-fA-F-]{36}$').hasMatch(id)) return null;
    final data = await _rpc('sajima_item_detail', {'p_id': id});
    return data is Map ? ItemDetail.fromJson(Map<String, dynamic>.from(data)) : null;
  }

  @override
  Future<List<Region>> regions() async =>
      _rows(await _rpc('sajima_region_list', const {})).map(Region.fromJson).toList();

  @override
  Future<DataStatus> status() async {
    final data = await _rpc('sajima_data_status', const {});
    return data is Map ? DataStatus.fromJson(Map<String, dynamic>.from(data)) : const DataStatus();
  }
}
