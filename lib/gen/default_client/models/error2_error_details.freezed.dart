// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'error2_error_details.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Error2ErrorDetails {


/// Create a copy of Error2ErrorDetails
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Error2ErrorDetailsCopyWith<Error2ErrorDetails> get copyWith => _$Error2ErrorDetailsCopyWithImpl<Error2ErrorDetails>(this as Error2ErrorDetails, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Error2ErrorDetails;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Error2ErrorDetails&&const DeepCollectionEquality().equals(other.fields, _this.fields)&&(identical(other.roomId, _this.roomId) || other.roomId == _this.roomId)&&(identical(other.deleteAfter, _this.deleteAfter) || other.deleteAfter == _this.deleteAfter)&&(identical(other.nextChangeAt, _this.nextChangeAt) || other.nextChangeAt == _this.nextChangeAt)&&(identical(other.retryAfterSeconds, _this.retryAfterSeconds) || other.retryAfterSeconds == _this.retryAfterSeconds)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as Error2ErrorDetails;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.fields),_this.roomId,_this.deleteAfter,_this.nextChangeAt,_this.retryAfterSeconds,_this.reason,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as Error2ErrorDetails;
  return 'Error2ErrorDetails(fields: ${_this.fields}, roomId: ${_this.roomId}, deleteAfter: ${_this.deleteAfter}, nextChangeAt: ${_this.nextChangeAt}, retryAfterSeconds: ${_this.retryAfterSeconds}, reason: ${_this.reason}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $Error2ErrorDetailsCopyWith<$Res>  {
  factory $Error2ErrorDetailsCopyWith(Error2ErrorDetails value, $Res Function(Error2ErrorDetails) _then) = _$Error2ErrorDetailsCopyWithImpl;
@useResult
$Res call({
@JsonKey(disallowNullValue: true, includeIfNull: false) List<String>? fields,@JsonKey(name: "room_id", disallowNullValue: true, includeIfNull: false) String? roomId,@JsonKey(name: "delete_after", disallowNullValue: true, includeIfNull: false, fromJson: Error2ErrorDetails._read_deleteAfter, toJson: Error2ErrorDetails._write_deleteAfter) DateTime? deleteAfter,@JsonKey(name: "next_change_at", disallowNullValue: true, includeIfNull: false, fromJson: Error2ErrorDetails._read_nextChangeAt, toJson: Error2ErrorDetails._write_nextChangeAt) DateTime? nextChangeAt,@JsonKey(name: "retry_after_seconds", disallowNullValue: true, includeIfNull: false, fromJson: Error2ErrorDetails._read_retryAfterSeconds, toJson: Error2ErrorDetails._write_retryAfterSeconds) int? retryAfterSeconds,@JsonKey(disallowNullValue: true, includeIfNull: false) String? reason,@JsonKey(readValue: Error2ErrorDetails._extras, fromJson: Error2ErrorDetails._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});




}
/// @nodoc
class _$Error2ErrorDetailsCopyWithImpl<$Res>
    implements $Error2ErrorDetailsCopyWith<$Res> {
  _$Error2ErrorDetailsCopyWithImpl(this._self, this._then);

  final Error2ErrorDetails _self;
  final $Res Function(Error2ErrorDetails) _then;

/// Create a copy of Error2ErrorDetails
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fields = freezed,Object? roomId = freezed,Object? deleteAfter = freezed,Object? nextChangeAt = freezed,Object? retryAfterSeconds = freezed,Object? reason = freezed,Object? additionalProperties = null,}) {
  return _then(Error2ErrorDetails(
fields: freezed == fields ? _self.fields : fields // ignore: cast_nullable_to_non_nullable
as List<String>?,roomId: freezed == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as String?,deleteAfter: freezed == deleteAfter ? _self.deleteAfter : deleteAfter // ignore: cast_nullable_to_non_nullable
as DateTime?,nextChangeAt: freezed == nextChangeAt ? _self.nextChangeAt : nextChangeAt // ignore: cast_nullable_to_non_nullable
as DateTime?,retryAfterSeconds: freezed == retryAfterSeconds ? _self.retryAfterSeconds : retryAfterSeconds // ignore: cast_nullable_to_non_nullable
as int?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}

}


/// Adds pattern-matching-related methods to [Error2ErrorDetails].
extension Error2ErrorDetailsPatterns on Error2ErrorDetails {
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
