// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RentalItem _$RentalItemFromJson(Map<String, dynamic> json) => _RentalItem(
  id: json['id'] as String,
  name: json['name'] as String,
  category: json['category'] as String? ?? 'etc',
  isFree: json['is_free'] as bool?,
  rentalFee: (json['rental_fee'] as num?)?.toInt(),
  feeVerified: json['fee_verified'] as bool? ?? false,
  hasDepositHint: json['has_deposit_hint'] as bool? ?? false,
  institutionName: json['institution_name'] as String?,
  address: json['address'] as String?,
  sido: json['sido'] as String?,
  sigungu: json['sigungu'] as String?,
  latitude: (json['latitude'] as num?)?.toDouble(),
  longitude: (json['longitude'] as num?)?.toDouble(),
  imageUrl: json['image_url'] as String?,
  distanceM: (json['distance_m'] as num?)?.toDouble(),
);

Map<String, dynamic> _$RentalItemToJson(_RentalItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'category': instance.category,
      'is_free': instance.isFree,
      'rental_fee': instance.rentalFee,
      'fee_verified': instance.feeVerified,
      'has_deposit_hint': instance.hasDepositHint,
      'institution_name': instance.institutionName,
      'address': instance.address,
      'sido': instance.sido,
      'sigungu': instance.sigungu,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'image_url': instance.imageUrl,
      'distance_m': instance.distanceM,
    };

_ItemDetail _$ItemDetailFromJson(Map<String, dynamic> json) => _ItemDetail(
  id: json['id'] as String,
  sourceResourceId: json['source_resource_id'] as String,
  name: json['name'] as String,
  category: json['category'] as String? ?? 'etc',
  originalCategory: json['original_category'] as String?,
  institutionName: json['institution_name'] as String?,
  address: json['address'] as String?,
  latitude: (json['latitude'] as num?)?.toDouble(),
  longitude: (json['longitude'] as num?)?.toDouble(),
  sido: json['sido'] as String?,
  sigungu: json['sigungu'] as String?,
  rentalFee: (json['rental_fee'] as num?)?.toInt(),
  feeVerified: json['fee_verified'] as bool? ?? false,
  deposit: (json['deposit'] as num?)?.toInt(),
  hasDepositHint: json['has_deposit_hint'] as bool? ?? false,
  isFree: json['is_free'] as bool?,
  usePossible: json['use_possible'] as bool?,
  rentalPeriod: json['rental_period'] as String?,
  eligibility: json['eligibility'] as String?,
  operatingHours: json['operating_hours'] as String?,
  phone: json['phone'] as String?,
  imageUrl: json['image_url'] as String?,
  reservationUrl: json['reservation_url'] as String?,
  description: json['description'] as String?,
  caution: json['caution'] as String?,
  usagePurpose: json['usage_purpose'] as String?,
  sourceUrl: json['source_url'] as String,
  sourceUpdatedAt: json['source_updated_at'] as String?,
  syncedAt: json['synced_at'] as String?,
  isActive: json['is_active'] as bool? ?? true,
);

Map<String, dynamic> _$ItemDetailToJson(_ItemDetail instance) =>
    <String, dynamic>{
      'id': instance.id,
      'source_resource_id': instance.sourceResourceId,
      'name': instance.name,
      'category': instance.category,
      'original_category': instance.originalCategory,
      'institution_name': instance.institutionName,
      'address': instance.address,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'sido': instance.sido,
      'sigungu': instance.sigungu,
      'rental_fee': instance.rentalFee,
      'fee_verified': instance.feeVerified,
      'deposit': instance.deposit,
      'has_deposit_hint': instance.hasDepositHint,
      'is_free': instance.isFree,
      'use_possible': instance.usePossible,
      'rental_period': instance.rentalPeriod,
      'eligibility': instance.eligibility,
      'operating_hours': instance.operatingHours,
      'phone': instance.phone,
      'image_url': instance.imageUrl,
      'reservation_url': instance.reservationUrl,
      'description': instance.description,
      'caution': instance.caution,
      'usage_purpose': instance.usagePurpose,
      'source_url': instance.sourceUrl,
      'source_updated_at': instance.sourceUpdatedAt,
      'synced_at': instance.syncedAt,
      'is_active': instance.isActive,
    };

_MapPlace _$MapPlaceFromJson(Map<String, dynamic> json) => _MapPlace(
  placeKey: json['place_key'] as String,
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
  institutionName: json['institution_name'] as String?,
  address: json['address'] as String?,
  itemCount: (json['item_count'] as num?)?.toInt() ?? 0,
  freeCount: (json['free_count'] as num?)?.toInt() ?? 0,
  topCategory: json['top_category'] as String? ?? 'etc',
);

Map<String, dynamic> _$MapPlaceToJson(_MapPlace instance) => <String, dynamic>{
  'place_key': instance.placeKey,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'institution_name': instance.institutionName,
  'address': instance.address,
  'item_count': instance.itemCount,
  'free_count': instance.freeCount,
  'top_category': instance.topCategory,
};

_Region _$RegionFromJson(Map<String, dynamic> json) => _Region(
  sido: json['sido'] as String,
  sigungu: json['sigungu'] as String,
  itemCount: (json['item_count'] as num?)?.toInt() ?? 0,
  freeCount: (json['free_count'] as num?)?.toInt() ?? 0,
  centerLat: (json['center_lat'] as num?)?.toDouble(),
  centerLng: (json['center_lng'] as num?)?.toDouble(),
);

Map<String, dynamic> _$RegionToJson(_Region instance) => <String, dynamic>{
  'sido': instance.sido,
  'sigungu': instance.sigungu,
  'item_count': instance.itemCount,
  'free_count': instance.freeCount,
  'center_lat': instance.centerLat,
  'center_lng': instance.centerLng,
};

_DataStatus _$DataStatusFromJson(Map<String, dynamic> json) => _DataStatus(
  lastSyncedAt: json['last_synced_at'] as String?,
  itemCount: (json['item_count'] as num?)?.toInt() ?? 0,
  freeCount: (json['free_count'] as num?)?.toInt() ?? 0,
  withCoords: (json['with_coords'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$DataStatusToJson(_DataStatus instance) =>
    <String, dynamic>{
      'last_synced_at': instance.lastSyncedAt,
      'item_count': instance.itemCount,
      'free_count': instance.freeCount,
      'with_coords': instance.withCoords,
    };

_FavoriteEntry _$FavoriteEntryFromJson(Map<String, dynamic> json) =>
    _FavoriteEntry(
      item: RentalItem.fromJson(json['item'] as Map<String, dynamic>),
      savedAt: json['saved_at'] as String,
    );

Map<String, dynamic> _$FavoriteEntryToJson(_FavoriteEntry instance) =>
    <String, dynamic>{
      'item': instance.item.toJson(),
      'saved_at': instance.savedAt,
    };
