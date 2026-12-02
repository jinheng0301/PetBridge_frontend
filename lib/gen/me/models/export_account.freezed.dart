// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'export_account.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ExportAccount {


/// Create a copy of ExportAccount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportAccountCopyWith<ExportAccount> get copyWith => _$ExportAccountCopyWithImpl<ExportAccount>(this as ExportAccount, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExportAccount;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportAccount&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.nickname, _this.nickname) || other.nickname == _this.nickname)&&(identical(other.nativeLang, _this.nativeLang) || other.nativeLang == _this.nativeLang)&&(identical(other.mbti, _this.mbti) || other.mbti == _this.mbti)&&(identical(other.petType, _this.petType) || other.petType == _this.petType)&&(identical(other.ageBand, _this.ageBand) || other.ageBand == _this.ageBand)&&(identical(other.tz, _this.tz) || other.tz == _this.tz)&&(identical(other.region, _this.region) || other.region == _this.region)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.onboardedAt, _this.onboardedAt) || other.onboardedAt == _this.onboardedAt)&&(identical(other.deleteAfter, _this.deleteAfter) || other.deleteAfter == _this.deleteAfter)&&const DeepCollectionEquality().equals(other.loginProviders, _this.loginProviders)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as ExportAccount;
  return Object.hash(runtimeType,_this.userId,_this.nickname,_this.nativeLang,_this.mbti,_this.petType,_this.ageBand,_this.tz,_this.region,_this.status,_this.createdAt,_this.onboardedAt,_this.deleteAfter,const DeepCollectionEquality().hash(_this.loginProviders),const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as ExportAccount;
  return 'ExportAccount(userId: ${_this.userId}, nickname: ${_this.nickname}, nativeLang: ${_this.nativeLang}, mbti: ${_this.mbti}, petType: ${_this.petType}, ageBand: ${_this.ageBand}, tz: ${_this.tz}, region: ${_this.region}, status: ${_this.status}, createdAt: ${_this.createdAt}, onboardedAt: ${_this.onboardedAt}, deleteAfter: ${_this.deleteAfter}, loginProviders: ${_this.loginProviders}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $ExportAccountCopyWith<$Res>  {
  factory $ExportAccountCopyWith(ExportAccount value, $Res Function(ExportAccount) _then) = _$ExportAccountCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "user_id", required: true, disallowNullValue: true) String userId,@JsonKey(includeIfNull: false) String? nickname,@JsonKey(name: "native_lang", includeIfNull: false) String? nativeLang,@JsonKey(includeIfNull: false) String? mbti,@JsonKey(name: "pet_type", includeIfNull: false) String? petType,@JsonKey(name: "age_band", includeIfNull: false) String? ageBand,@JsonKey(includeIfNull: false) String? tz,@JsonKey(includeIfNull: false) String? region,@JsonKey(required: true, disallowNullValue: true) String status,@JsonKey(name: "created_at", required: true, disallowNullValue: true, fromJson: ExportAccount._read_createdAt, toJson: ExportAccount._write_createdAt) DateTime createdAt,@JsonKey(name: "onboarded_at", includeIfNull: false, fromJson: ExportAccount._read_onboardedAt, toJson: ExportAccount._write_onboardedAt) DateTime? onboardedAt,@JsonKey(name: "delete_after", includeIfNull: false, fromJson: ExportAccount._read_deleteAfter, toJson: ExportAccount._write_deleteAfter) DateTime? deleteAfter,@JsonKey(name: "login_providers", required: true, disallowNullValue: true) List<String> loginProviders,@JsonKey(readValue: ExportAccount._extras, fromJson: ExportAccount._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});




}
/// @nodoc
class _$ExportAccountCopyWithImpl<$Res>
    implements $ExportAccountCopyWith<$Res> {
  _$ExportAccountCopyWithImpl(this._self, this._then);

  final ExportAccount _self;
  final $Res Function(ExportAccount) _then;

/// Create a copy of ExportAccount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? nickname = freezed,Object? nativeLang = freezed,Object? mbti = freezed,Object? petType = freezed,Object? ageBand = freezed,Object? tz = freezed,Object? region = freezed,Object? status = null,Object? createdAt = null,Object? onboardedAt = freezed,Object? deleteAfter = freezed,Object? loginProviders = null,Object? additionalProperties = null,}) {
  return _then(ExportAccount(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,nickname: freezed == nickname ? _self.nickname : nickname // ignore: cast_nullable_to_non_nullable
as String?,nativeLang: freezed == nativeLang ? _self.nativeLang : nativeLang // ignore: cast_nullable_to_non_nullable
as String?,mbti: freezed == mbti ? _self.mbti : mbti // ignore: cast_nullable_to_non_nullable
as String?,petType: freezed == petType ? _self.petType : petType // ignore: cast_nullable_to_non_nullable
as String?,ageBand: freezed == ageBand ? _self.ageBand : ageBand // ignore: cast_nullable_to_non_nullable
as String?,tz: freezed == tz ? _self.tz : tz // ignore: cast_nullable_to_non_nullable
as String?,region: freezed == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,onboardedAt: freezed == onboardedAt ? _self.onboardedAt : onboardedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deleteAfter: freezed == deleteAfter ? _self.deleteAfter : deleteAfter // ignore: cast_nullable_to_non_nullable
as DateTime?,loginProviders: null == loginProviders ? _self.loginProviders : loginProviders // ignore: cast_nullable_to_non_nullable
as List<String>,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}

}


/// Adds pattern-matching-related methods to [ExportAccount].
extension ExportAccountPatterns on ExportAccount {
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
