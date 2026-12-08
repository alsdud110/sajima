// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RentalItem {

 String get id; String get name; String get category; bool? get isFree; int? get rentalFee; bool get feeVerified; bool get hasDepositHint; String? get institutionName; String? get address; String? get sido; String? get sigungu; double? get latitude; double? get longitude; String? get imageUrl; double? get distanceM;
/// Create a copy of RentalItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RentalItemCopyWith<RentalItem> get copyWith => _$RentalItemCopyWithImpl<RentalItem>(this as RentalItem, _$identity);

  /// Serializes this RentalItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RentalItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RentalItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.isFree, _this.isFree) || other.isFree == _this.isFree)&&(identical(other.rentalFee, _this.rentalFee) || other.rentalFee == _this.rentalFee)&&(identical(other.feeVerified, _this.feeVerified) || other.feeVerified == _this.feeVerified)&&(identical(other.hasDepositHint, _this.hasDepositHint) || other.hasDepositHint == _this.hasDepositHint)&&(identical(other.institutionName, _this.institutionName) || other.institutionName == _this.institutionName)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.sido, _this.sido) || other.sido == _this.sido)&&(identical(other.sigungu, _this.sigungu) || other.sigungu == _this.sigungu)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.distanceM, _this.distanceM) || other.distanceM == _this.distanceM));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RentalItem;
  return Object.hash(runtimeType,_this.id,_this.name,_this.category,_this.isFree,_this.rentalFee,_this.feeVerified,_this.hasDepositHint,_this.institutionName,_this.address,_this.sido,_this.sigungu,_this.latitude,_this.longitude,_this.imageUrl,_this.distanceM);
}

@override
String toString() {
  final _this = this as RentalItem;
  return 'RentalItem(id: ${_this.id}, name: ${_this.name}, category: ${_this.category}, isFree: ${_this.isFree}, rentalFee: ${_this.rentalFee}, feeVerified: ${_this.feeVerified}, hasDepositHint: ${_this.hasDepositHint}, institutionName: ${_this.institutionName}, address: ${_this.address}, sido: ${_this.sido}, sigungu: ${_this.sigungu}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, imageUrl: ${_this.imageUrl}, distanceM: ${_this.distanceM})';
}


}

/// @nodoc
abstract mixin class $RentalItemCopyWith<$Res>  {
  factory $RentalItemCopyWith(RentalItem value, $Res Function(RentalItem) _then) = _$RentalItemCopyWithImpl;
@useResult
$Res call({
 String id, String name, String category, bool? isFree, int? rentalFee, bool feeVerified, bool hasDepositHint, String? institutionName, String? address, String? sido, String? sigungu, double? latitude, double? longitude, String? imageUrl, double? distanceM
});




}
/// @nodoc
class _$RentalItemCopyWithImpl<$Res>
    implements $RentalItemCopyWith<$Res> {
  _$RentalItemCopyWithImpl(this._self, this._then);

  final RentalItem _self;
  final $Res Function(RentalItem) _then;

/// Create a copy of RentalItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? category = null,Object? isFree = freezed,Object? rentalFee = freezed,Object? feeVerified = null,Object? hasDepositHint = null,Object? institutionName = freezed,Object? address = freezed,Object? sido = freezed,Object? sigungu = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? imageUrl = freezed,Object? distanceM = freezed,}) {
  return _then(RentalItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,isFree: freezed == isFree ? _self.isFree : isFree // ignore: cast_nullable_to_non_nullable
as bool?,rentalFee: freezed == rentalFee ? _self.rentalFee : rentalFee // ignore: cast_nullable_to_non_nullable
as int?,feeVerified: null == feeVerified ? _self.feeVerified : feeVerified // ignore: cast_nullable_to_non_nullable
as bool,hasDepositHint: null == hasDepositHint ? _self.hasDepositHint : hasDepositHint // ignore: cast_nullable_to_non_nullable
as bool,institutionName: freezed == institutionName ? _self.institutionName : institutionName // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,sido: freezed == sido ? _self.sido : sido // ignore: cast_nullable_to_non_nullable
as String?,sigungu: freezed == sigungu ? _self.sigungu : sigungu // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,distanceM: freezed == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [RentalItem].
extension RentalItemPatterns on RentalItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RentalItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RentalItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RentalItem value)  $default,){
final _that = this;
switch (_that) {
case _RentalItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RentalItem value)?  $default,){
final _that = this;
switch (_that) {
case _RentalItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String category,  bool? isFree,  int? rentalFee,  bool feeVerified,  bool hasDepositHint,  String? institutionName,  String? address,  String? sido,  String? sigungu,  double? latitude,  double? longitude,  String? imageUrl,  double? distanceM)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RentalItem() when $default != null:
return $default(_that.id,_that.name,_that.category,_that.isFree,_that.rentalFee,_that.feeVerified,_that.hasDepositHint,_that.institutionName,_that.address,_that.sido,_that.sigungu,_that.latitude,_that.longitude,_that.imageUrl,_that.distanceM);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String category,  bool? isFree,  int? rentalFee,  bool feeVerified,  bool hasDepositHint,  String? institutionName,  String? address,  String? sido,  String? sigungu,  double? latitude,  double? longitude,  String? imageUrl,  double? distanceM)  $default,) {final _that = this;
switch (_that) {
case _RentalItem():
return $default(_that.id,_that.name,_that.category,_that.isFree,_that.rentalFee,_that.feeVerified,_that.hasDepositHint,_that.institutionName,_that.address,_that.sido,_that.sigungu,_that.latitude,_that.longitude,_that.imageUrl,_that.distanceM);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String category,  bool? isFree,  int? rentalFee,  bool feeVerified,  bool hasDepositHint,  String? institutionName,  String? address,  String? sido,  String? sigungu,  double? latitude,  double? longitude,  String? imageUrl,  double? distanceM)?  $default,) {final _that = this;
switch (_that) {
case _RentalItem() when $default != null:
return $default(_that.id,_that.name,_that.category,_that.isFree,_that.rentalFee,_that.feeVerified,_that.hasDepositHint,_that.institutionName,_that.address,_that.sido,_that.sigungu,_that.latitude,_that.longitude,_that.imageUrl,_that.distanceM);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RentalItem extends RentalItem {
  const _RentalItem({required this.id, required this.name, this.category = 'etc', this.isFree, this.rentalFee, this.feeVerified = false, this.hasDepositHint = false, this.institutionName, this.address, this.sido, this.sigungu, this.latitude, this.longitude, this.imageUrl, this.distanceM}): super._();
  factory _RentalItem.fromJson(Map<String, dynamic> json) => _$RentalItemFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  String category;
@override final  bool? isFree;
@override final  int? rentalFee;
@override@JsonKey() final  bool feeVerified;
@override@JsonKey() final  bool hasDepositHint;
@override final  String? institutionName;
@override final  String? address;
@override final  String? sido;
@override final  String? sigungu;
@override final  double? latitude;
@override final  double? longitude;
@override final  String? imageUrl;
@override final  double? distanceM;

/// Create a copy of RentalItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RentalItemCopyWith<_RentalItem> get copyWith => __$RentalItemCopyWithImpl<_RentalItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RentalItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RentalItem&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.isFree, isFree) || other.isFree == isFree)&&(identical(other.rentalFee, rentalFee) || other.rentalFee == rentalFee)&&(identical(other.feeVerified, feeVerified) || other.feeVerified == feeVerified)&&(identical(other.hasDepositHint, hasDepositHint) || other.hasDepositHint == hasDepositHint)&&(identical(other.institutionName, institutionName) || other.institutionName == institutionName)&&(identical(other.address, address) || other.address == address)&&(identical(other.sido, sido) || other.sido == sido)&&(identical(other.sigungu, sigungu) || other.sigungu == sigungu)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.distanceM, distanceM) || other.distanceM == distanceM));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,category,isFree,rentalFee,feeVerified,hasDepositHint,institutionName,address,sido,sigungu,latitude,longitude,imageUrl,distanceM);
}

@override
String toString() {
    return 'RentalItem(id: $id, name: $name, category: $category, isFree: $isFree, rentalFee: $rentalFee, feeVerified: $feeVerified, hasDepositHint: $hasDepositHint, institutionName: $institutionName, address: $address, sido: $sido, sigungu: $sigungu, latitude: $latitude, longitude: $longitude, imageUrl: $imageUrl, distanceM: $distanceM)';
}


}

/// @nodoc
abstract mixin class _$RentalItemCopyWith<$Res> implements $RentalItemCopyWith<$Res> {
  factory _$RentalItemCopyWith(_RentalItem value, $Res Function(_RentalItem) _then) = __$RentalItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String category, bool? isFree, int? rentalFee, bool feeVerified, bool hasDepositHint, String? institutionName, String? address, String? sido, String? sigungu, double? latitude, double? longitude, String? imageUrl, double? distanceM
});




}
/// @nodoc
class __$RentalItemCopyWithImpl<$Res>
    implements _$RentalItemCopyWith<$Res> {
  __$RentalItemCopyWithImpl(this._self, this._then);

  final _RentalItem _self;
  final $Res Function(_RentalItem) _then;

/// Create a copy of RentalItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? category = null,Object? isFree = freezed,Object? rentalFee = freezed,Object? feeVerified = null,Object? hasDepositHint = null,Object? institutionName = freezed,Object? address = freezed,Object? sido = freezed,Object? sigungu = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? imageUrl = freezed,Object? distanceM = freezed,}) {
  return _then(_RentalItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,isFree: freezed == isFree ? _self.isFree : isFree // ignore: cast_nullable_to_non_nullable
as bool?,rentalFee: freezed == rentalFee ? _self.rentalFee : rentalFee // ignore: cast_nullable_to_non_nullable
as int?,feeVerified: null == feeVerified ? _self.feeVerified : feeVerified // ignore: cast_nullable_to_non_nullable
as bool,hasDepositHint: null == hasDepositHint ? _self.hasDepositHint : hasDepositHint // ignore: cast_nullable_to_non_nullable
as bool,institutionName: freezed == institutionName ? _self.institutionName : institutionName // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,sido: freezed == sido ? _self.sido : sido // ignore: cast_nullable_to_non_nullable
as String?,sigungu: freezed == sigungu ? _self.sigungu : sigungu // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,distanceM: freezed == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$ItemDetail {

 String get id; String get sourceResourceId; String get name; String get category; String? get originalCategory; String? get institutionName; String? get address; double? get latitude; double? get longitude; String? get sido; String? get sigungu; int? get rentalFee; bool get feeVerified; int? get deposit; bool get hasDepositHint; bool? get isFree; bool? get usePossible; String? get rentalPeriod; String? get eligibility; String? get operatingHours; String? get phone; String? get imageUrl; String? get reservationUrl; String? get description; String? get caution; String? get usagePurpose; String get sourceUrl; String? get sourceUpdatedAt; String? get syncedAt; bool get isActive;
/// Create a copy of ItemDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemDetailCopyWith<ItemDetail> get copyWith => _$ItemDetailCopyWithImpl<ItemDetail>(this as ItemDetail, _$identity);

  /// Serializes this ItemDetail to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ItemDetail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemDetail&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.sourceResourceId, _this.sourceResourceId) || other.sourceResourceId == _this.sourceResourceId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.originalCategory, _this.originalCategory) || other.originalCategory == _this.originalCategory)&&(identical(other.institutionName, _this.institutionName) || other.institutionName == _this.institutionName)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.sido, _this.sido) || other.sido == _this.sido)&&(identical(other.sigungu, _this.sigungu) || other.sigungu == _this.sigungu)&&(identical(other.rentalFee, _this.rentalFee) || other.rentalFee == _this.rentalFee)&&(identical(other.feeVerified, _this.feeVerified) || other.feeVerified == _this.feeVerified)&&(identical(other.deposit, _this.deposit) || other.deposit == _this.deposit)&&(identical(other.hasDepositHint, _this.hasDepositHint) || other.hasDepositHint == _this.hasDepositHint)&&(identical(other.isFree, _this.isFree) || other.isFree == _this.isFree)&&(identical(other.usePossible, _this.usePossible) || other.usePossible == _this.usePossible)&&(identical(other.rentalPeriod, _this.rentalPeriod) || other.rentalPeriod == _this.rentalPeriod)&&(identical(other.eligibility, _this.eligibility) || other.eligibility == _this.eligibility)&&(identical(other.operatingHours, _this.operatingHours) || other.operatingHours == _this.operatingHours)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.reservationUrl, _this.reservationUrl) || other.reservationUrl == _this.reservationUrl)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.caution, _this.caution) || other.caution == _this.caution)&&(identical(other.usagePurpose, _this.usagePurpose) || other.usagePurpose == _this.usagePurpose)&&(identical(other.sourceUrl, _this.sourceUrl) || other.sourceUrl == _this.sourceUrl)&&(identical(other.sourceUpdatedAt, _this.sourceUpdatedAt) || other.sourceUpdatedAt == _this.sourceUpdatedAt)&&(identical(other.syncedAt, _this.syncedAt) || other.syncedAt == _this.syncedAt)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ItemDetail;
  return Object.hashAll([runtimeType,_this.id,_this.sourceResourceId,_this.name,_this.category,_this.originalCategory,_this.institutionName,_this.address,_this.latitude,_this.longitude,_this.sido,_this.sigungu,_this.rentalFee,_this.feeVerified,_this.deposit,_this.hasDepositHint,_this.isFree,_this.usePossible,_this.rentalPeriod,_this.eligibility,_this.operatingHours,_this.phone,_this.imageUrl,_this.reservationUrl,_this.description,_this.caution,_this.usagePurpose,_this.sourceUrl,_this.sourceUpdatedAt,_this.syncedAt,_this.isActive]);
}

@override
String toString() {
  final _this = this as ItemDetail;
  return 'ItemDetail(id: ${_this.id}, sourceResourceId: ${_this.sourceResourceId}, name: ${_this.name}, category: ${_this.category}, originalCategory: ${_this.originalCategory}, institutionName: ${_this.institutionName}, address: ${_this.address}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, sido: ${_this.sido}, sigungu: ${_this.sigungu}, rentalFee: ${_this.rentalFee}, feeVerified: ${_this.feeVerified}, deposit: ${_this.deposit}, hasDepositHint: ${_this.hasDepositHint}, isFree: ${_this.isFree}, usePossible: ${_this.usePossible}, rentalPeriod: ${_this.rentalPeriod}, eligibility: ${_this.eligibility}, operatingHours: ${_this.operatingHours}, phone: ${_this.phone}, imageUrl: ${_this.imageUrl}, reservationUrl: ${_this.reservationUrl}, description: ${_this.description}, caution: ${_this.caution}, usagePurpose: ${_this.usagePurpose}, sourceUrl: ${_this.sourceUrl}, sourceUpdatedAt: ${_this.sourceUpdatedAt}, syncedAt: ${_this.syncedAt}, isActive: ${_this.isActive})';
}


}

/// @nodoc
abstract mixin class $ItemDetailCopyWith<$Res>  {
  factory $ItemDetailCopyWith(ItemDetail value, $Res Function(ItemDetail) _then) = _$ItemDetailCopyWithImpl;
@useResult
$Res call({
 String id, String sourceResourceId, String name, String category, String? originalCategory, String? institutionName, String? address, double? latitude, double? longitude, String? sido, String? sigungu, int? rentalFee, bool feeVerified, int? deposit, bool hasDepositHint, bool? isFree, bool? usePossible, String? rentalPeriod, String? eligibility, String? operatingHours, String? phone, String? imageUrl, String? reservationUrl, String? description, String? caution, String? usagePurpose, String sourceUrl, String? sourceUpdatedAt, String? syncedAt, bool isActive
});




}
/// @nodoc
class _$ItemDetailCopyWithImpl<$Res>
    implements $ItemDetailCopyWith<$Res> {
  _$ItemDetailCopyWithImpl(this._self, this._then);

  final ItemDetail _self;
  final $Res Function(ItemDetail) _then;

/// Create a copy of ItemDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? sourceResourceId = null,Object? name = null,Object? category = null,Object? originalCategory = freezed,Object? institutionName = freezed,Object? address = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? sido = freezed,Object? sigungu = freezed,Object? rentalFee = freezed,Object? feeVerified = null,Object? deposit = freezed,Object? hasDepositHint = null,Object? isFree = freezed,Object? usePossible = freezed,Object? rentalPeriod = freezed,Object? eligibility = freezed,Object? operatingHours = freezed,Object? phone = freezed,Object? imageUrl = freezed,Object? reservationUrl = freezed,Object? description = freezed,Object? caution = freezed,Object? usagePurpose = freezed,Object? sourceUrl = null,Object? sourceUpdatedAt = freezed,Object? syncedAt = freezed,Object? isActive = null,}) {
  return _then(ItemDetail(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sourceResourceId: null == sourceResourceId ? _self.sourceResourceId : sourceResourceId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,originalCategory: freezed == originalCategory ? _self.originalCategory : originalCategory // ignore: cast_nullable_to_non_nullable
as String?,institutionName: freezed == institutionName ? _self.institutionName : institutionName // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,sido: freezed == sido ? _self.sido : sido // ignore: cast_nullable_to_non_nullable
as String?,sigungu: freezed == sigungu ? _self.sigungu : sigungu // ignore: cast_nullable_to_non_nullable
as String?,rentalFee: freezed == rentalFee ? _self.rentalFee : rentalFee // ignore: cast_nullable_to_non_nullable
as int?,feeVerified: null == feeVerified ? _self.feeVerified : feeVerified // ignore: cast_nullable_to_non_nullable
as bool,deposit: freezed == deposit ? _self.deposit : deposit // ignore: cast_nullable_to_non_nullable
as int?,hasDepositHint: null == hasDepositHint ? _self.hasDepositHint : hasDepositHint // ignore: cast_nullable_to_non_nullable
as bool,isFree: freezed == isFree ? _self.isFree : isFree // ignore: cast_nullable_to_non_nullable
as bool?,usePossible: freezed == usePossible ? _self.usePossible : usePossible // ignore: cast_nullable_to_non_nullable
as bool?,rentalPeriod: freezed == rentalPeriod ? _self.rentalPeriod : rentalPeriod // ignore: cast_nullable_to_non_nullable
as String?,eligibility: freezed == eligibility ? _self.eligibility : eligibility // ignore: cast_nullable_to_non_nullable
as String?,operatingHours: freezed == operatingHours ? _self.operatingHours : operatingHours // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,reservationUrl: freezed == reservationUrl ? _self.reservationUrl : reservationUrl // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,caution: freezed == caution ? _self.caution : caution // ignore: cast_nullable_to_non_nullable
as String?,usagePurpose: freezed == usagePurpose ? _self.usagePurpose : usagePurpose // ignore: cast_nullable_to_non_nullable
as String?,sourceUrl: null == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String,sourceUpdatedAt: freezed == sourceUpdatedAt ? _self.sourceUpdatedAt : sourceUpdatedAt // ignore: cast_nullable_to_non_nullable
as String?,syncedAt: freezed == syncedAt ? _self.syncedAt : syncedAt // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ItemDetail].
extension ItemDetailPatterns on ItemDetail {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ItemDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ItemDetail() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ItemDetail value)  $default,){
final _that = this;
switch (_that) {
case _ItemDetail():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ItemDetail value)?  $default,){
final _that = this;
switch (_that) {
case _ItemDetail() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String sourceResourceId,  String name,  String category,  String? originalCategory,  String? institutionName,  String? address,  double? latitude,  double? longitude,  String? sido,  String? sigungu,  int? rentalFee,  bool feeVerified,  int? deposit,  bool hasDepositHint,  bool? isFree,  bool? usePossible,  String? rentalPeriod,  String? eligibility,  String? operatingHours,  String? phone,  String? imageUrl,  String? reservationUrl,  String? description,  String? caution,  String? usagePurpose,  String sourceUrl,  String? sourceUpdatedAt,  String? syncedAt,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ItemDetail() when $default != null:
return $default(_that.id,_that.sourceResourceId,_that.name,_that.category,_that.originalCategory,_that.institutionName,_that.address,_that.latitude,_that.longitude,_that.sido,_that.sigungu,_that.rentalFee,_that.feeVerified,_that.deposit,_that.hasDepositHint,_that.isFree,_that.usePossible,_that.rentalPeriod,_that.eligibility,_that.operatingHours,_that.phone,_that.imageUrl,_that.reservationUrl,_that.description,_that.caution,_that.usagePurpose,_that.sourceUrl,_that.sourceUpdatedAt,_that.syncedAt,_that.isActive);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String sourceResourceId,  String name,  String category,  String? originalCategory,  String? institutionName,  String? address,  double? latitude,  double? longitude,  String? sido,  String? sigungu,  int? rentalFee,  bool feeVerified,  int? deposit,  bool hasDepositHint,  bool? isFree,  bool? usePossible,  String? rentalPeriod,  String? eligibility,  String? operatingHours,  String? phone,  String? imageUrl,  String? reservationUrl,  String? description,  String? caution,  String? usagePurpose,  String sourceUrl,  String? sourceUpdatedAt,  String? syncedAt,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _ItemDetail():
return $default(_that.id,_that.sourceResourceId,_that.name,_that.category,_that.originalCategory,_that.institutionName,_that.address,_that.latitude,_that.longitude,_that.sido,_that.sigungu,_that.rentalFee,_that.feeVerified,_that.deposit,_that.hasDepositHint,_that.isFree,_that.usePossible,_that.rentalPeriod,_that.eligibility,_that.operatingHours,_that.phone,_that.imageUrl,_that.reservationUrl,_that.description,_that.caution,_that.usagePurpose,_that.sourceUrl,_that.sourceUpdatedAt,_that.syncedAt,_that.isActive);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String sourceResourceId,  String name,  String category,  String? originalCategory,  String? institutionName,  String? address,  double? latitude,  double? longitude,  String? sido,  String? sigungu,  int? rentalFee,  bool feeVerified,  int? deposit,  bool hasDepositHint,  bool? isFree,  bool? usePossible,  String? rentalPeriod,  String? eligibility,  String? operatingHours,  String? phone,  String? imageUrl,  String? reservationUrl,  String? description,  String? caution,  String? usagePurpose,  String sourceUrl,  String? sourceUpdatedAt,  String? syncedAt,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _ItemDetail() when $default != null:
return $default(_that.id,_that.sourceResourceId,_that.name,_that.category,_that.originalCategory,_that.institutionName,_that.address,_that.latitude,_that.longitude,_that.sido,_that.sigungu,_that.rentalFee,_that.feeVerified,_that.deposit,_that.hasDepositHint,_that.isFree,_that.usePossible,_that.rentalPeriod,_that.eligibility,_that.operatingHours,_that.phone,_that.imageUrl,_that.reservationUrl,_that.description,_that.caution,_that.usagePurpose,_that.sourceUrl,_that.sourceUpdatedAt,_that.syncedAt,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ItemDetail extends ItemDetail {
  const _ItemDetail({required this.id, required this.sourceResourceId, required this.name, this.category = 'etc', this.originalCategory, this.institutionName, this.address, this.latitude, this.longitude, this.sido, this.sigungu, this.rentalFee, this.feeVerified = false, this.deposit, this.hasDepositHint = false, this.isFree, this.usePossible, this.rentalPeriod, this.eligibility, this.operatingHours, this.phone, this.imageUrl, this.reservationUrl, this.description, this.caution, this.usagePurpose, required this.sourceUrl, this.sourceUpdatedAt, this.syncedAt, this.isActive = true}): super._();
  factory _ItemDetail.fromJson(Map<String, dynamic> json) => _$ItemDetailFromJson(json);

@override final  String id;
@override final  String sourceResourceId;
@override final  String name;
@override@JsonKey() final  String category;
@override final  String? originalCategory;
@override final  String? institutionName;
@override final  String? address;
@override final  double? latitude;
@override final  double? longitude;
@override final  String? sido;
@override final  String? sigungu;
@override final  int? rentalFee;
@override@JsonKey() final  bool feeVerified;
@override final  int? deposit;
@override@JsonKey() final  bool hasDepositHint;
@override final  bool? isFree;
@override final  bool? usePossible;
@override final  String? rentalPeriod;
@override final  String? eligibility;
@override final  String? operatingHours;
@override final  String? phone;
@override final  String? imageUrl;
@override final  String? reservationUrl;
@override final  String? description;
@override final  String? caution;
@override final  String? usagePurpose;
@override final  String sourceUrl;
@override final  String? sourceUpdatedAt;
@override final  String? syncedAt;
@override@JsonKey() final  bool isActive;

/// Create a copy of ItemDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemDetailCopyWith<_ItemDetail> get copyWith => __$ItemDetailCopyWithImpl<_ItemDetail>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItemDetailToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemDetail&&(identical(other.id, id) || other.id == id)&&(identical(other.sourceResourceId, sourceResourceId) || other.sourceResourceId == sourceResourceId)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.originalCategory, originalCategory) || other.originalCategory == originalCategory)&&(identical(other.institutionName, institutionName) || other.institutionName == institutionName)&&(identical(other.address, address) || other.address == address)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.sido, sido) || other.sido == sido)&&(identical(other.sigungu, sigungu) || other.sigungu == sigungu)&&(identical(other.rentalFee, rentalFee) || other.rentalFee == rentalFee)&&(identical(other.feeVerified, feeVerified) || other.feeVerified == feeVerified)&&(identical(other.deposit, deposit) || other.deposit == deposit)&&(identical(other.hasDepositHint, hasDepositHint) || other.hasDepositHint == hasDepositHint)&&(identical(other.isFree, isFree) || other.isFree == isFree)&&(identical(other.usePossible, usePossible) || other.usePossible == usePossible)&&(identical(other.rentalPeriod, rentalPeriod) || other.rentalPeriod == rentalPeriod)&&(identical(other.eligibility, eligibility) || other.eligibility == eligibility)&&(identical(other.operatingHours, operatingHours) || other.operatingHours == operatingHours)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.reservationUrl, reservationUrl) || other.reservationUrl == reservationUrl)&&(identical(other.description, description) || other.description == description)&&(identical(other.caution, caution) || other.caution == caution)&&(identical(other.usagePurpose, usagePurpose) || other.usagePurpose == usagePurpose)&&(identical(other.sourceUrl, sourceUrl) || other.sourceUrl == sourceUrl)&&(identical(other.sourceUpdatedAt, sourceUpdatedAt) || other.sourceUpdatedAt == sourceUpdatedAt)&&(identical(other.syncedAt, syncedAt) || other.syncedAt == syncedAt)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,sourceResourceId,name,category,originalCategory,institutionName,address,latitude,longitude,sido,sigungu,rentalFee,feeVerified,deposit,hasDepositHint,isFree,usePossible,rentalPeriod,eligibility,operatingHours,phone,imageUrl,reservationUrl,description,caution,usagePurpose,sourceUrl,sourceUpdatedAt,syncedAt,isActive]);
}

@override
String toString() {
    return 'ItemDetail(id: $id, sourceResourceId: $sourceResourceId, name: $name, category: $category, originalCategory: $originalCategory, institutionName: $institutionName, address: $address, latitude: $latitude, longitude: $longitude, sido: $sido, sigungu: $sigungu, rentalFee: $rentalFee, feeVerified: $feeVerified, deposit: $deposit, hasDepositHint: $hasDepositHint, isFree: $isFree, usePossible: $usePossible, rentalPeriod: $rentalPeriod, eligibility: $eligibility, operatingHours: $operatingHours, phone: $phone, imageUrl: $imageUrl, reservationUrl: $reservationUrl, description: $description, caution: $caution, usagePurpose: $usagePurpose, sourceUrl: $sourceUrl, sourceUpdatedAt: $sourceUpdatedAt, syncedAt: $syncedAt, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$ItemDetailCopyWith<$Res> implements $ItemDetailCopyWith<$Res> {
  factory _$ItemDetailCopyWith(_ItemDetail value, $Res Function(_ItemDetail) _then) = __$ItemDetailCopyWithImpl;
@override @useResult
$Res call({
 String id, String sourceResourceId, String name, String category, String? originalCategory, String? institutionName, String? address, double? latitude, double? longitude, String? sido, String? sigungu, int? rentalFee, bool feeVerified, int? deposit, bool hasDepositHint, bool? isFree, bool? usePossible, String? rentalPeriod, String? eligibility, String? operatingHours, String? phone, String? imageUrl, String? reservationUrl, String? description, String? caution, String? usagePurpose, String sourceUrl, String? sourceUpdatedAt, String? syncedAt, bool isActive
});




}
/// @nodoc
class __$ItemDetailCopyWithImpl<$Res>
    implements _$ItemDetailCopyWith<$Res> {
  __$ItemDetailCopyWithImpl(this._self, this._then);

  final _ItemDetail _self;
  final $Res Function(_ItemDetail) _then;

/// Create a copy of ItemDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? sourceResourceId = null,Object? name = null,Object? category = null,Object? originalCategory = freezed,Object? institutionName = freezed,Object? address = freezed,Object? latitude = freezed,Object? longitude = freezed,Object? sido = freezed,Object? sigungu = freezed,Object? rentalFee = freezed,Object? feeVerified = null,Object? deposit = freezed,Object? hasDepositHint = null,Object? isFree = freezed,Object? usePossible = freezed,Object? rentalPeriod = freezed,Object? eligibility = freezed,Object? operatingHours = freezed,Object? phone = freezed,Object? imageUrl = freezed,Object? reservationUrl = freezed,Object? description = freezed,Object? caution = freezed,Object? usagePurpose = freezed,Object? sourceUrl = null,Object? sourceUpdatedAt = freezed,Object? syncedAt = freezed,Object? isActive = null,}) {
  return _then(_ItemDetail(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sourceResourceId: null == sourceResourceId ? _self.sourceResourceId : sourceResourceId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,originalCategory: freezed == originalCategory ? _self.originalCategory : originalCategory // ignore: cast_nullable_to_non_nullable
as String?,institutionName: freezed == institutionName ? _self.institutionName : institutionName // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,sido: freezed == sido ? _self.sido : sido // ignore: cast_nullable_to_non_nullable
as String?,sigungu: freezed == sigungu ? _self.sigungu : sigungu // ignore: cast_nullable_to_non_nullable
as String?,rentalFee: freezed == rentalFee ? _self.rentalFee : rentalFee // ignore: cast_nullable_to_non_nullable
as int?,feeVerified: null == feeVerified ? _self.feeVerified : feeVerified // ignore: cast_nullable_to_non_nullable
as bool,deposit: freezed == deposit ? _self.deposit : deposit // ignore: cast_nullable_to_non_nullable
as int?,hasDepositHint: null == hasDepositHint ? _self.hasDepositHint : hasDepositHint // ignore: cast_nullable_to_non_nullable
as bool,isFree: freezed == isFree ? _self.isFree : isFree // ignore: cast_nullable_to_non_nullable
as bool?,usePossible: freezed == usePossible ? _self.usePossible : usePossible // ignore: cast_nullable_to_non_nullable
as bool?,rentalPeriod: freezed == rentalPeriod ? _self.rentalPeriod : rentalPeriod // ignore: cast_nullable_to_non_nullable
as String?,eligibility: freezed == eligibility ? _self.eligibility : eligibility // ignore: cast_nullable_to_non_nullable
as String?,operatingHours: freezed == operatingHours ? _self.operatingHours : operatingHours // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,reservationUrl: freezed == reservationUrl ? _self.reservationUrl : reservationUrl // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,caution: freezed == caution ? _self.caution : caution // ignore: cast_nullable_to_non_nullable
as String?,usagePurpose: freezed == usagePurpose ? _self.usagePurpose : usagePurpose // ignore: cast_nullable_to_non_nullable
as String?,sourceUrl: null == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String,sourceUpdatedAt: freezed == sourceUpdatedAt ? _self.sourceUpdatedAt : sourceUpdatedAt // ignore: cast_nullable_to_non_nullable
as String?,syncedAt: freezed == syncedAt ? _self.syncedAt : syncedAt // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$MapPlace {

 String get placeKey; double get latitude; double get longitude; String? get institutionName; String? get address; int get itemCount; int get freeCount; String get topCategory;
/// Create a copy of MapPlace
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MapPlaceCopyWith<MapPlace> get copyWith => _$MapPlaceCopyWithImpl<MapPlace>(this as MapPlace, _$identity);

  /// Serializes this MapPlace to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MapPlace;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MapPlace&&(identical(other.placeKey, _this.placeKey) || other.placeKey == _this.placeKey)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.institutionName, _this.institutionName) || other.institutionName == _this.institutionName)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.itemCount, _this.itemCount) || other.itemCount == _this.itemCount)&&(identical(other.freeCount, _this.freeCount) || other.freeCount == _this.freeCount)&&(identical(other.topCategory, _this.topCategory) || other.topCategory == _this.topCategory));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MapPlace;
  return Object.hash(runtimeType,_this.placeKey,_this.latitude,_this.longitude,_this.institutionName,_this.address,_this.itemCount,_this.freeCount,_this.topCategory);
}

@override
String toString() {
  final _this = this as MapPlace;
  return 'MapPlace(placeKey: ${_this.placeKey}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, institutionName: ${_this.institutionName}, address: ${_this.address}, itemCount: ${_this.itemCount}, freeCount: ${_this.freeCount}, topCategory: ${_this.topCategory})';
}


}

/// @nodoc
abstract mixin class $MapPlaceCopyWith<$Res>  {
  factory $MapPlaceCopyWith(MapPlace value, $Res Function(MapPlace) _then) = _$MapPlaceCopyWithImpl;
@useResult
$Res call({
 String placeKey, double latitude, double longitude, String? institutionName, String? address, int itemCount, int freeCount, String topCategory
});




}
/// @nodoc
class _$MapPlaceCopyWithImpl<$Res>
    implements $MapPlaceCopyWith<$Res> {
  _$MapPlaceCopyWithImpl(this._self, this._then);

  final MapPlace _self;
  final $Res Function(MapPlace) _then;

/// Create a copy of MapPlace
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? placeKey = null,Object? latitude = null,Object? longitude = null,Object? institutionName = freezed,Object? address = freezed,Object? itemCount = null,Object? freeCount = null,Object? topCategory = null,}) {
  return _then(MapPlace(
placeKey: null == placeKey ? _self.placeKey : placeKey // ignore: cast_nullable_to_non_nullable
as String,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,institutionName: freezed == institutionName ? _self.institutionName : institutionName // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,itemCount: null == itemCount ? _self.itemCount : itemCount // ignore: cast_nullable_to_non_nullable
as int,freeCount: null == freeCount ? _self.freeCount : freeCount // ignore: cast_nullable_to_non_nullable
as int,topCategory: null == topCategory ? _self.topCategory : topCategory // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MapPlace].
extension MapPlacePatterns on MapPlace {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MapPlace value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MapPlace() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MapPlace value)  $default,){
final _that = this;
switch (_that) {
case _MapPlace():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MapPlace value)?  $default,){
final _that = this;
switch (_that) {
case _MapPlace() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String placeKey,  double latitude,  double longitude,  String? institutionName,  String? address,  int itemCount,  int freeCount,  String topCategory)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MapPlace() when $default != null:
return $default(_that.placeKey,_that.latitude,_that.longitude,_that.institutionName,_that.address,_that.itemCount,_that.freeCount,_that.topCategory);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String placeKey,  double latitude,  double longitude,  String? institutionName,  String? address,  int itemCount,  int freeCount,  String topCategory)  $default,) {final _that = this;
switch (_that) {
case _MapPlace():
return $default(_that.placeKey,_that.latitude,_that.longitude,_that.institutionName,_that.address,_that.itemCount,_that.freeCount,_that.topCategory);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String placeKey,  double latitude,  double longitude,  String? institutionName,  String? address,  int itemCount,  int freeCount,  String topCategory)?  $default,) {final _that = this;
switch (_that) {
case _MapPlace() when $default != null:
return $default(_that.placeKey,_that.latitude,_that.longitude,_that.institutionName,_that.address,_that.itemCount,_that.freeCount,_that.topCategory);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MapPlace implements MapPlace {
  const _MapPlace({required this.placeKey, required this.latitude, required this.longitude, this.institutionName, this.address, this.itemCount = 0, this.freeCount = 0, this.topCategory = 'etc'});
  factory _MapPlace.fromJson(Map<String, dynamic> json) => _$MapPlaceFromJson(json);

@override final  String placeKey;
@override final  double latitude;
@override final  double longitude;
@override final  String? institutionName;
@override final  String? address;
@override@JsonKey() final  int itemCount;
@override@JsonKey() final  int freeCount;
@override@JsonKey() final  String topCategory;

/// Create a copy of MapPlace
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MapPlaceCopyWith<_MapPlace> get copyWith => __$MapPlaceCopyWithImpl<_MapPlace>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MapPlaceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MapPlace&&(identical(other.placeKey, placeKey) || other.placeKey == placeKey)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.institutionName, institutionName) || other.institutionName == institutionName)&&(identical(other.address, address) || other.address == address)&&(identical(other.itemCount, itemCount) || other.itemCount == itemCount)&&(identical(other.freeCount, freeCount) || other.freeCount == freeCount)&&(identical(other.topCategory, topCategory) || other.topCategory == topCategory));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,placeKey,latitude,longitude,institutionName,address,itemCount,freeCount,topCategory);
}

@override
String toString() {
    return 'MapPlace(placeKey: $placeKey, latitude: $latitude, longitude: $longitude, institutionName: $institutionName, address: $address, itemCount: $itemCount, freeCount: $freeCount, topCategory: $topCategory)';
}


}

/// @nodoc
abstract mixin class _$MapPlaceCopyWith<$Res> implements $MapPlaceCopyWith<$Res> {
  factory _$MapPlaceCopyWith(_MapPlace value, $Res Function(_MapPlace) _then) = __$MapPlaceCopyWithImpl;
@override @useResult
$Res call({
 String placeKey, double latitude, double longitude, String? institutionName, String? address, int itemCount, int freeCount, String topCategory
});




}
/// @nodoc
class __$MapPlaceCopyWithImpl<$Res>
    implements _$MapPlaceCopyWith<$Res> {
  __$MapPlaceCopyWithImpl(this._self, this._then);

  final _MapPlace _self;
  final $Res Function(_MapPlace) _then;

/// Create a copy of MapPlace
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? placeKey = null,Object? latitude = null,Object? longitude = null,Object? institutionName = freezed,Object? address = freezed,Object? itemCount = null,Object? freeCount = null,Object? topCategory = null,}) {
  return _then(_MapPlace(
placeKey: null == placeKey ? _self.placeKey : placeKey // ignore: cast_nullable_to_non_nullable
as String,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,institutionName: freezed == institutionName ? _self.institutionName : institutionName // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,itemCount: null == itemCount ? _self.itemCount : itemCount // ignore: cast_nullable_to_non_nullable
as int,freeCount: null == freeCount ? _self.freeCount : freeCount // ignore: cast_nullable_to_non_nullable
as int,topCategory: null == topCategory ? _self.topCategory : topCategory // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Region {

 String get sido; String get sigungu; int get itemCount; int get freeCount; double? get centerLat; double? get centerLng;
/// Create a copy of Region
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RegionCopyWith<Region> get copyWith => _$RegionCopyWithImpl<Region>(this as Region, _$identity);

  /// Serializes this Region to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Region;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Region&&(identical(other.sido, _this.sido) || other.sido == _this.sido)&&(identical(other.sigungu, _this.sigungu) || other.sigungu == _this.sigungu)&&(identical(other.itemCount, _this.itemCount) || other.itemCount == _this.itemCount)&&(identical(other.freeCount, _this.freeCount) || other.freeCount == _this.freeCount)&&(identical(other.centerLat, _this.centerLat) || other.centerLat == _this.centerLat)&&(identical(other.centerLng, _this.centerLng) || other.centerLng == _this.centerLng));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Region;
  return Object.hash(runtimeType,_this.sido,_this.sigungu,_this.itemCount,_this.freeCount,_this.centerLat,_this.centerLng);
}

@override
String toString() {
  final _this = this as Region;
  return 'Region(sido: ${_this.sido}, sigungu: ${_this.sigungu}, itemCount: ${_this.itemCount}, freeCount: ${_this.freeCount}, centerLat: ${_this.centerLat}, centerLng: ${_this.centerLng})';
}


}

/// @nodoc
abstract mixin class $RegionCopyWith<$Res>  {
  factory $RegionCopyWith(Region value, $Res Function(Region) _then) = _$RegionCopyWithImpl;
@useResult
$Res call({
 String sido, String sigungu, int itemCount, int freeCount, double? centerLat, double? centerLng
});




}
/// @nodoc
class _$RegionCopyWithImpl<$Res>
    implements $RegionCopyWith<$Res> {
  _$RegionCopyWithImpl(this._self, this._then);

  final Region _self;
  final $Res Function(Region) _then;

/// Create a copy of Region
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sido = null,Object? sigungu = null,Object? itemCount = null,Object? freeCount = null,Object? centerLat = freezed,Object? centerLng = freezed,}) {
  return _then(Region(
sido: null == sido ? _self.sido : sido // ignore: cast_nullable_to_non_nullable
as String,sigungu: null == sigungu ? _self.sigungu : sigungu // ignore: cast_nullable_to_non_nullable
as String,itemCount: null == itemCount ? _self.itemCount : itemCount // ignore: cast_nullable_to_non_nullable
as int,freeCount: null == freeCount ? _self.freeCount : freeCount // ignore: cast_nullable_to_non_nullable
as int,centerLat: freezed == centerLat ? _self.centerLat : centerLat // ignore: cast_nullable_to_non_nullable
as double?,centerLng: freezed == centerLng ? _self.centerLng : centerLng // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [Region].
extension RegionPatterns on Region {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Region value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Region() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Region value)  $default,){
final _that = this;
switch (_that) {
case _Region():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Region value)?  $default,){
final _that = this;
switch (_that) {
case _Region() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String sido,  String sigungu,  int itemCount,  int freeCount,  double? centerLat,  double? centerLng)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Region() when $default != null:
return $default(_that.sido,_that.sigungu,_that.itemCount,_that.freeCount,_that.centerLat,_that.centerLng);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String sido,  String sigungu,  int itemCount,  int freeCount,  double? centerLat,  double? centerLng)  $default,) {final _that = this;
switch (_that) {
case _Region():
return $default(_that.sido,_that.sigungu,_that.itemCount,_that.freeCount,_that.centerLat,_that.centerLng);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String sido,  String sigungu,  int itemCount,  int freeCount,  double? centerLat,  double? centerLng)?  $default,) {final _that = this;
switch (_that) {
case _Region() when $default != null:
return $default(_that.sido,_that.sigungu,_that.itemCount,_that.freeCount,_that.centerLat,_that.centerLng);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Region extends Region {
  const _Region({required this.sido, required this.sigungu, this.itemCount = 0, this.freeCount = 0, this.centerLat, this.centerLng}): super._();
  factory _Region.fromJson(Map<String, dynamic> json) => _$RegionFromJson(json);

@override final  String sido;
@override final  String sigungu;
@override@JsonKey() final  int itemCount;
@override@JsonKey() final  int freeCount;
@override final  double? centerLat;
@override final  double? centerLng;

/// Create a copy of Region
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RegionCopyWith<_Region> get copyWith => __$RegionCopyWithImpl<_Region>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RegionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Region&&(identical(other.sido, sido) || other.sido == sido)&&(identical(other.sigungu, sigungu) || other.sigungu == sigungu)&&(identical(other.itemCount, itemCount) || other.itemCount == itemCount)&&(identical(other.freeCount, freeCount) || other.freeCount == freeCount)&&(identical(other.centerLat, centerLat) || other.centerLat == centerLat)&&(identical(other.centerLng, centerLng) || other.centerLng == centerLng));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,sido,sigungu,itemCount,freeCount,centerLat,centerLng);
}

@override
String toString() {
    return 'Region(sido: $sido, sigungu: $sigungu, itemCount: $itemCount, freeCount: $freeCount, centerLat: $centerLat, centerLng: $centerLng)';
}


}

/// @nodoc
abstract mixin class _$RegionCopyWith<$Res> implements $RegionCopyWith<$Res> {
  factory _$RegionCopyWith(_Region value, $Res Function(_Region) _then) = __$RegionCopyWithImpl;
@override @useResult
$Res call({
 String sido, String sigungu, int itemCount, int freeCount, double? centerLat, double? centerLng
});




}
/// @nodoc
class __$RegionCopyWithImpl<$Res>
    implements _$RegionCopyWith<$Res> {
  __$RegionCopyWithImpl(this._self, this._then);

  final _Region _self;
  final $Res Function(_Region) _then;

/// Create a copy of Region
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sido = null,Object? sigungu = null,Object? itemCount = null,Object? freeCount = null,Object? centerLat = freezed,Object? centerLng = freezed,}) {
  return _then(_Region(
sido: null == sido ? _self.sido : sido // ignore: cast_nullable_to_non_nullable
as String,sigungu: null == sigungu ? _self.sigungu : sigungu // ignore: cast_nullable_to_non_nullable
as String,itemCount: null == itemCount ? _self.itemCount : itemCount // ignore: cast_nullable_to_non_nullable
as int,freeCount: null == freeCount ? _self.freeCount : freeCount // ignore: cast_nullable_to_non_nullable
as int,centerLat: freezed == centerLat ? _self.centerLat : centerLat // ignore: cast_nullable_to_non_nullable
as double?,centerLng: freezed == centerLng ? _self.centerLng : centerLng // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$DataStatus {

 String? get lastSyncedAt; int get itemCount; int get freeCount; int get withCoords;
/// Create a copy of DataStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DataStatusCopyWith<DataStatus> get copyWith => _$DataStatusCopyWithImpl<DataStatus>(this as DataStatus, _$identity);

  /// Serializes this DataStatus to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DataStatus;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DataStatus&&(identical(other.lastSyncedAt, _this.lastSyncedAt) || other.lastSyncedAt == _this.lastSyncedAt)&&(identical(other.itemCount, _this.itemCount) || other.itemCount == _this.itemCount)&&(identical(other.freeCount, _this.freeCount) || other.freeCount == _this.freeCount)&&(identical(other.withCoords, _this.withCoords) || other.withCoords == _this.withCoords));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DataStatus;
  return Object.hash(runtimeType,_this.lastSyncedAt,_this.itemCount,_this.freeCount,_this.withCoords);
}

@override
String toString() {
  final _this = this as DataStatus;
  return 'DataStatus(lastSyncedAt: ${_this.lastSyncedAt}, itemCount: ${_this.itemCount}, freeCount: ${_this.freeCount}, withCoords: ${_this.withCoords})';
}


}

/// @nodoc
abstract mixin class $DataStatusCopyWith<$Res>  {
  factory $DataStatusCopyWith(DataStatus value, $Res Function(DataStatus) _then) = _$DataStatusCopyWithImpl;
@useResult
$Res call({
 String? lastSyncedAt, int itemCount, int freeCount, int withCoords
});




}
/// @nodoc
class _$DataStatusCopyWithImpl<$Res>
    implements $DataStatusCopyWith<$Res> {
  _$DataStatusCopyWithImpl(this._self, this._then);

  final DataStatus _self;
  final $Res Function(DataStatus) _then;

/// Create a copy of DataStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lastSyncedAt = freezed,Object? itemCount = null,Object? freeCount = null,Object? withCoords = null,}) {
  return _then(DataStatus(
lastSyncedAt: freezed == lastSyncedAt ? _self.lastSyncedAt : lastSyncedAt // ignore: cast_nullable_to_non_nullable
as String?,itemCount: null == itemCount ? _self.itemCount : itemCount // ignore: cast_nullable_to_non_nullable
as int,freeCount: null == freeCount ? _self.freeCount : freeCount // ignore: cast_nullable_to_non_nullable
as int,withCoords: null == withCoords ? _self.withCoords : withCoords // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DataStatus].
extension DataStatusPatterns on DataStatus {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DataStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DataStatus() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DataStatus value)  $default,){
final _that = this;
switch (_that) {
case _DataStatus():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DataStatus value)?  $default,){
final _that = this;
switch (_that) {
case _DataStatus() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? lastSyncedAt,  int itemCount,  int freeCount,  int withCoords)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DataStatus() when $default != null:
return $default(_that.lastSyncedAt,_that.itemCount,_that.freeCount,_that.withCoords);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? lastSyncedAt,  int itemCount,  int freeCount,  int withCoords)  $default,) {final _that = this;
switch (_that) {
case _DataStatus():
return $default(_that.lastSyncedAt,_that.itemCount,_that.freeCount,_that.withCoords);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? lastSyncedAt,  int itemCount,  int freeCount,  int withCoords)?  $default,) {final _that = this;
switch (_that) {
case _DataStatus() when $default != null:
return $default(_that.lastSyncedAt,_that.itemCount,_that.freeCount,_that.withCoords);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DataStatus implements DataStatus {
  const _DataStatus({this.lastSyncedAt, this.itemCount = 0, this.freeCount = 0, this.withCoords = 0});
  factory _DataStatus.fromJson(Map<String, dynamic> json) => _$DataStatusFromJson(json);

@override final  String? lastSyncedAt;
@override@JsonKey() final  int itemCount;
@override@JsonKey() final  int freeCount;
@override@JsonKey() final  int withCoords;

/// Create a copy of DataStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DataStatusCopyWith<_DataStatus> get copyWith => __$DataStatusCopyWithImpl<_DataStatus>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DataStatusToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DataStatus&&(identical(other.lastSyncedAt, lastSyncedAt) || other.lastSyncedAt == lastSyncedAt)&&(identical(other.itemCount, itemCount) || other.itemCount == itemCount)&&(identical(other.freeCount, freeCount) || other.freeCount == freeCount)&&(identical(other.withCoords, withCoords) || other.withCoords == withCoords));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,lastSyncedAt,itemCount,freeCount,withCoords);
}

@override
String toString() {
    return 'DataStatus(lastSyncedAt: $lastSyncedAt, itemCount: $itemCount, freeCount: $freeCount, withCoords: $withCoords)';
}


}

/// @nodoc
abstract mixin class _$DataStatusCopyWith<$Res> implements $DataStatusCopyWith<$Res> {
  factory _$DataStatusCopyWith(_DataStatus value, $Res Function(_DataStatus) _then) = __$DataStatusCopyWithImpl;
@override @useResult
$Res call({
 String? lastSyncedAt, int itemCount, int freeCount, int withCoords
});




}
/// @nodoc
class __$DataStatusCopyWithImpl<$Res>
    implements _$DataStatusCopyWith<$Res> {
  __$DataStatusCopyWithImpl(this._self, this._then);

  final _DataStatus _self;
  final $Res Function(_DataStatus) _then;

/// Create a copy of DataStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lastSyncedAt = freezed,Object? itemCount = null,Object? freeCount = null,Object? withCoords = null,}) {
  return _then(_DataStatus(
lastSyncedAt: freezed == lastSyncedAt ? _self.lastSyncedAt : lastSyncedAt // ignore: cast_nullable_to_non_nullable
as String?,itemCount: null == itemCount ? _self.itemCount : itemCount // ignore: cast_nullable_to_non_nullable
as int,freeCount: null == freeCount ? _self.freeCount : freeCount // ignore: cast_nullable_to_non_nullable
as int,withCoords: null == withCoords ? _self.withCoords : withCoords // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$FavoriteEntry {

 RentalItem get item; String get savedAt;
/// Create a copy of FavoriteEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavoriteEntryCopyWith<FavoriteEntry> get copyWith => _$FavoriteEntryCopyWithImpl<FavoriteEntry>(this as FavoriteEntry, _$identity);

  /// Serializes this FavoriteEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FavoriteEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FavoriteEntry&&(identical(other.item, _this.item) || other.item == _this.item)&&(identical(other.savedAt, _this.savedAt) || other.savedAt == _this.savedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FavoriteEntry;
  return Object.hash(runtimeType,_this.item,_this.savedAt);
}

@override
String toString() {
  final _this = this as FavoriteEntry;
  return 'FavoriteEntry(item: ${_this.item}, savedAt: ${_this.savedAt})';
}


}

/// @nodoc
abstract mixin class $FavoriteEntryCopyWith<$Res>  {
  factory $FavoriteEntryCopyWith(FavoriteEntry value, $Res Function(FavoriteEntry) _then) = _$FavoriteEntryCopyWithImpl;
@useResult
$Res call({
 RentalItem item, String savedAt
});


$RentalItemCopyWith<$Res> get item;

}
/// @nodoc
class _$FavoriteEntryCopyWithImpl<$Res>
    implements $FavoriteEntryCopyWith<$Res> {
  _$FavoriteEntryCopyWithImpl(this._self, this._then);

  final FavoriteEntry _self;
  final $Res Function(FavoriteEntry) _then;

/// Create a copy of FavoriteEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? item = null,Object? savedAt = null,}) {
  return _then(FavoriteEntry(
item: null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as RentalItem,savedAt: null == savedAt ? _self.savedAt : savedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of FavoriteEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RentalItemCopyWith<$Res> get item {
  
  return $RentalItemCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}
}


/// Adds pattern-matching-related methods to [FavoriteEntry].
extension FavoriteEntryPatterns on FavoriteEntry {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FavoriteEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FavoriteEntry() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FavoriteEntry value)  $default,){
final _that = this;
switch (_that) {
case _FavoriteEntry():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FavoriteEntry value)?  $default,){
final _that = this;
switch (_that) {
case _FavoriteEntry() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RentalItem item,  String savedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FavoriteEntry() when $default != null:
return $default(_that.item,_that.savedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RentalItem item,  String savedAt)  $default,) {final _that = this;
switch (_that) {
case _FavoriteEntry():
return $default(_that.item,_that.savedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RentalItem item,  String savedAt)?  $default,) {final _that = this;
switch (_that) {
case _FavoriteEntry() when $default != null:
return $default(_that.item,_that.savedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FavoriteEntry implements FavoriteEntry {
  const _FavoriteEntry({required this.item, required this.savedAt});
  factory _FavoriteEntry.fromJson(Map<String, dynamic> json) => _$FavoriteEntryFromJson(json);

@override final  RentalItem item;
@override final  String savedAt;

/// Create a copy of FavoriteEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FavoriteEntryCopyWith<_FavoriteEntry> get copyWith => __$FavoriteEntryCopyWithImpl<_FavoriteEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FavoriteEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavoriteEntry&&(identical(other.item, item) || other.item == item)&&(identical(other.savedAt, savedAt) || other.savedAt == savedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,item,savedAt);
}

@override
String toString() {
    return 'FavoriteEntry(item: $item, savedAt: $savedAt)';
}


}

/// @nodoc
abstract mixin class _$FavoriteEntryCopyWith<$Res> implements $FavoriteEntryCopyWith<$Res> {
  factory _$FavoriteEntryCopyWith(_FavoriteEntry value, $Res Function(_FavoriteEntry) _then) = __$FavoriteEntryCopyWithImpl;
@override @useResult
$Res call({
 RentalItem item, String savedAt
});


@override $RentalItemCopyWith<$Res> get item;

}
/// @nodoc
class __$FavoriteEntryCopyWithImpl<$Res>
    implements _$FavoriteEntryCopyWith<$Res> {
  __$FavoriteEntryCopyWithImpl(this._self, this._then);

  final _FavoriteEntry _self;
  final $Res Function(_FavoriteEntry) _then;

/// Create a copy of FavoriteEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? item = null,Object? savedAt = null,}) {
  return _then(_FavoriteEntry(
item: null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as RentalItem,savedAt: null == savedAt ? _self.savedAt : savedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of FavoriteEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RentalItemCopyWith<$Res> get item {
  
  return $RentalItemCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}
}

// dart format on
