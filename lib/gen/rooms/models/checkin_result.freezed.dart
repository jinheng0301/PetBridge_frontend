// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'checkin_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CheckinResult {


/// Create a copy of CheckinResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CheckinResultCopyWith<CheckinResult> get copyWith => _$CheckinResultCopyWithImpl<CheckinResult>(this as CheckinResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CheckinResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CheckinResult&&(identical(other.already, _this.already) || other.already == _this.already)&&(identical(other.energyGained, _this.energyGained) || other.energyGained == _this.energyGained)&&(identical(other.bonusGained, _this.bonusGained) || other.bonusGained == _this.bonusGained)&&(identical(other.checkinExpiresAt, _this.checkinExpiresAt) || other.checkinExpiresAt == _this.checkinExpiresAt)&&(identical(other.energyTotal, _this.energyTotal) || other.energyTotal == _this.energyTotal)&&(identical(other.nextThreshold, _this.nextThreshold) || other.nextThreshold == _this.nextThreshold)&&const DeepCollectionEquality().equals(other.unlocked, _this.unlocked)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as CheckinResult;
  return Object.hash(runtimeType,_this.already,_this.energyGained,_this.bonusGained,_this.checkinExpiresAt,_this.energyTotal,_this.nextThreshold,const DeepCollectionEquality().hash(_this.unlocked),const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as CheckinResult;
  return 'CheckinResult(already: ${_this.already}, energyGained: ${_this.energyGained}, bonusGained: ${_this.bonusGained}, checkinExpiresAt: ${_this.checkinExpiresAt}, energyTotal: ${_this.energyTotal}, nextThreshold: ${_this.nextThreshold}, unlocked: ${_this.unlocked}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $CheckinResultCopyWith<$Res>  {
  factory $CheckinResultCopyWith(CheckinResult value, $Res Function(CheckinResult) _then) = _$CheckinResultCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true) bool already,@JsonKey(name: "energy_gained", required: true, disallowNullValue: true, fromJson: CheckinResult._read_energyGained, toJson: CheckinResult._write_energyGained) int energyGained,@JsonKey(name: "bonus_gained", required: true, disallowNullValue: true, fromJson: CheckinResult._read_bonusGained, toJson: CheckinResult._write_bonusGained) int bonusGained,@JsonKey(name: "checkin_expires_at", required: true, disallowNullValue: true, fromJson: CheckinResult._read_checkinExpiresAt, toJson: CheckinResult._write_checkinExpiresAt) DateTime checkinExpiresAt,@JsonKey(name: "energy_total", required: true, disallowNullValue: true, fromJson: CheckinResult._read_energyTotal, toJson: CheckinResult._write_energyTotal) int energyTotal,@JsonKey(name: "next_threshold", required: true, fromJson: CheckinResult._read_nextThreshold, toJson: CheckinResult._write_nextThreshold) int? nextThreshold,@JsonKey(required: true, disallowNullValue: true) List<String> unlocked,@JsonKey(readValue: CheckinResult._extras, fromJson: CheckinResult._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});




}
/// @nodoc
class _$CheckinResultCopyWithImpl<$Res>
    implements $CheckinResultCopyWith<$Res> {
  _$CheckinResultCopyWithImpl(this._self, this._then);

  final CheckinResult _self;
  final $Res Function(CheckinResult) _then;

/// Create a copy of CheckinResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? already = null,Object? energyGained = null,Object? bonusGained = null,Object? checkinExpiresAt = null,Object? energyTotal = null,Object? nextThreshold = freezed,Object? unlocked = null,Object? additionalProperties = null,}) {
  return _then(CheckinResult(
already: null == already ? _self.already : already // ignore: cast_nullable_to_non_nullable
as bool,energyGained: null == energyGained ? _self.energyGained : energyGained // ignore: cast_nullable_to_non_nullable
as int,bonusGained: null == bonusGained ? _self.bonusGained : bonusGained // ignore: cast_nullable_to_non_nullable
as int,checkinExpiresAt: null == checkinExpiresAt ? _self.checkinExpiresAt : checkinExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,energyTotal: null == energyTotal ? _self.energyTotal : energyTotal // ignore: cast_nullable_to_non_nullable
as int,nextThreshold: freezed == nextThreshold ? _self.nextThreshold : nextThreshold // ignore: cast_nullable_to_non_nullable
as int?,unlocked: null == unlocked ? _self.unlocked : unlocked // ignore: cast_nullable_to_non_nullable
as List<String>,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}

}


/// Adds pattern-matching-related methods to [CheckinResult].
extension CheckinResultPatterns on CheckinResult {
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
