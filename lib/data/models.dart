import 'package:freezed_annotation/freezed_annotation.dart';

part 'models.freezed.dart';
part 'models.g.dart';

/// 목록 카드용 물품 요약 (sajima_search_items / sajima_place_items 응답 한 줄).
@freezed
abstract class RentalItem with _$RentalItem {
  const RentalItem._();

  const factory RentalItem({
    required String id,
    required String name,
    @Default('etc') String category,
    bool? isFree,
    int? rentalFee,
    @Default(false) bool feeVerified,
    @Default(false) bool hasDepositHint,
    String? institutionName,
    String? address,
    String? sido,
    String? sigungu,
    double? latitude,
    double? longitude,
    String? imageUrl,
    double? distanceM,
  }) = _RentalItem;

  factory RentalItem.fromJson(Map<String, dynamic> json) => _$RentalItemFromJson(json);

  bool get hasCoords => latitude != null && longitude != null;
}

/// 물품 상세 (sajima_item_detail 응답). API 에 없는 값은 null.
@freezed
abstract class ItemDetail with _$ItemDetail {
  const ItemDetail._();

  const factory ItemDetail({
    required String id,
    required String sourceResourceId,
    required String name,
    @Default('etc') String category,
    String? originalCategory,
    String? institutionName,
    String? address,
    double? latitude,
    double? longitude,
    String? sido,
    String? sigungu,
    int? rentalFee,
    @Default(false) bool feeVerified,
    int? deposit,
    @Default(false) bool hasDepositHint,
    bool? isFree,
    bool? usePossible,
    String? rentalPeriod,
    String? eligibility,
    String? operatingHours,
    String? phone,
    String? imageUrl,
    String? reservationUrl,
    String? description,
    String? caution,
    String? usagePurpose,
    required String sourceUrl,
    String? sourceUpdatedAt,
    String? syncedAt,
    @Default(true) bool isActive,
  }) = _ItemDetail;

  factory ItemDetail.fromJson(Map<String, dynamic> json) => _$ItemDetailFromJson(json);

  bool get hasCoords => latitude != null && longitude != null;

  RentalItem toSummary() => RentalItem(
        id: id,
        name: name,
        category: category,
        isFree: isFree,
        rentalFee: rentalFee,
        feeVerified: feeVerified,
        hasDepositHint: hasDepositHint,
        institutionName: institutionName,
        address: address,
        sido: sido,
        sigungu: sigungu,
        latitude: latitude,
        longitude: longitude,
        imageUrl: imageUrl,
      );
}

/// 지도 마커 하나 = 같은 좌표·같은 기관의 물품 묶음.
@freezed
abstract class MapPlace with _$MapPlace {
  const factory MapPlace({
    required String placeKey,
    required double latitude,
    required double longitude,
    String? institutionName,
    String? address,
    @Default(0) int itemCount,
    @Default(0) int freeCount,
    @Default('etc') String topCategory,
  }) = _MapPlace;

  factory MapPlace.fromJson(Map<String, dynamic> json) => _$MapPlaceFromJson(json);
}

/// 지역 선택 목록 (데이터가 있는 시군구만).
@freezed
abstract class Region with _$Region {
  const Region._();

  const factory Region({
    required String sido,
    required String sigungu,
    @Default(0) int itemCount,
    @Default(0) int freeCount,
    double? centerLat,
    double? centerLng,
  }) = _Region;

  factory Region.fromJson(Map<String, dynamic> json) => _$RegionFromJson(json);

  String get label => sido == sigungu ? sido : '$sido $sigungu';
  String get shortLabel => sido == sigungu ? sido : sigungu;
}

@freezed
abstract class DataStatus with _$DataStatus {
  const factory DataStatus({
    String? lastSyncedAt,
    @Default(0) int itemCount,
    @Default(0) int freeCount,
    @Default(0) int withCoords,
  }) = _DataStatus;

  factory DataStatus.fromJson(Map<String, dynamic> json) => _$DataStatusFromJson(json);
}

/// 찜: 물품 요약을 함께 저장해 오프라인·원본 삭제 후에도 목록이 보인다.
@freezed
abstract class FavoriteEntry with _$FavoriteEntry {
  const factory FavoriteEntry({
    required RentalItem item,
    required String savedAt,
  }) = _FavoriteEntry;

  factory FavoriteEntry.fromJson(Map<String, dynamic> json) => _$FavoriteEntryFromJson(json);
}

enum SearchSort {
  distance('가까운 순'),
  fee('저렴한 순'),
  relevance('정확도 순');

  const SearchSort(this.label);
  final String label;
}

class SearchPage {
  const SearchPage({required this.items, required this.totalCount});
  final List<RentalItem> items;
  final int totalCount;
}

/// 검색 요청. terms 는 동의어까지 펼친 검색어(첫 번째가 사용자가 입력한 말).
class SearchRequest {
  const SearchRequest({
    this.terms = const [],
    this.category,
    this.freeOnly = false,
    this.sido,
    this.sigungu,
    this.lat,
    this.lng,
    this.radiusM,
    this.sort = SearchSort.distance,
    this.limit = 20,
    this.offset = 0,
  });

  final List<String> terms;
  final String? category;
  final bool freeOnly;
  final String? sido;
  final String? sigungu;
  final double? lat;
  final double? lng;
  final int? radiusM;
  final SearchSort sort;
  final int limit;
  final int offset;

  Map<String, dynamic> toRpc() => {
        'p_terms': terms.isEmpty ? null : terms,
        'p_category': category,
        'p_free_only': freeOnly,
        'p_sido': sido,
        'p_sigungu': sigungu,
        'p_lat': lat,
        'p_lng': lng,
        'p_radius_m': radiusM,
        'p_sort': sort.name,
        'p_limit': limit,
        'p_offset': offset,
      };
}

class GeoBounds {
  const GeoBounds({required this.south, required this.west, required this.north, required this.east});
  final double south;
  final double west;
  final double north;
  final double east;

  bool contains(double lat, double lng) => lat >= south && lat <= north && lng >= west && lng <= east;
}
