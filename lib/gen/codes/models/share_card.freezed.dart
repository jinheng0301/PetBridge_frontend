// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'share_card.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ShareCard {


/// Create a copy of ShareCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShareCardCopyWith<ShareCard> get copyWith => _$ShareCardCopyWithImpl<ShareCard>(this as ShareCard, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ShareCard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShareCard&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.petType, _this.petType) || other.petType == _this.petType)&&(identical(other.memberCount, _this.memberCount) || other.memberCount == _this.memberCount)&&(identical(other.capacity, _this.capacity) || other.capacity == _this.capacity)&&const DeepCollectionEquality().equals(other.memberPets, _this.memberPets)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as ShareCard;
  return Object.hash(runtimeType,_this.code,_this.status,_this.expiresAt,_this.petType,_this.memberCount,_this.capacity,const DeepCollectionEquality().hash(_this.memberPets),const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as ShareCard;
  return 'ShareCard(code: ${_this.code}, status: ${_this.status}, expiresAt: ${_this.expiresAt}, petType: ${_this.petType}, memberCount: ${_this.memberCount}, capacity: ${_this.capacity}, memberPets: ${_this.memberPets}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $ShareCardCopyWith<$Res>  {
  factory $ShareCardCopyWith(ShareCard value, $Res Function(ShareCard) _then) = _$ShareCardCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true) String code,@JsonKey(required: true, disallowNullValue: true, fromJson: ShareCard._read_status, toJson: ShareCard._write_status) ShareCardStatus status,@JsonKey(name: "expires_at", required: true, disallowNullValue: true, fromJson: ShareCard._read_expiresAt, toJson: ShareCard._write_expiresAt) DateTime expiresAt,@JsonKey(name: "pet_type", required: true) String? petType,@JsonKey(name: "member_count", required: true, disallowNullValue: true, fromJson: ShareCard._read_memberCount, toJson: ShareCard._write_memberCount) int memberCount,@JsonKey(required: true, disallowNullValue: true, fromJson: ShareCard._read_capacity, toJson: ShareCard._write_capacity) int capacity,@JsonKey(name: "member_pets", required: true, disallowNullValue: true) List<String> memberPets,@JsonKey(readValue: ShareCard._extras, fromJson: ShareCard._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});




}
/// @nodoc
class _$ShareCardCopyWithImpl<$Res>
    implements $ShareCardCopyWith<$Res> {
  _$ShareCardCopyWithImpl(this._self, this._then);

  final ShareCard _self;
  final $Res Function(ShareCard) _then;

/// Create a copy of ShareCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? status = null,Object? expiresAt = null,Object? petType = freezed,Object? memberCount = null,Object? capacity = null,Object? memberPets = null,Object? additionalProperties = null,}) {
  return _then(ShareCard(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShareCardStatus,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,petType: freezed == petType ? _self.petType : petType // ignore: cast_nullable_to_non_nullable
as String?,memberCount: null == memberCount ? _self.memberCount : memberCount // ignore: cast_nullable_to_non_nullable
as int,capacity: null == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int,memberPets: null == memberPets ? _self.memberPets : memberPets // ignore: cast_nullable_to_non_nullable
as List<String>,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}

}


/// Adds pattern-matching-related methods to [ShareCard].
extension ShareCardPatterns on ShareCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({required TResult orElse(),}){
final _that = this;
switch (_that) {
case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(){
final _that = this;
switch (_that) {
case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(){
final _that = this;
switch (_that) {
case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({required TResult orElse(),}) {final _that = this;
switch (_that) {
case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>() {final _that = this;
switch (_that) {
case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>() {final _that = this;
switch (_that) {
case _:
  return null;

}
}

}

// dart format on
