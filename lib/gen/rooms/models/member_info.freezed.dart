// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'member_info.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MemberInfo {


/// Create a copy of MemberInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemberInfoCopyWith<MemberInfo> get copyWith => _$MemberInfoCopyWithImpl<MemberInfo>(this as MemberInfo, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MemberInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemberInfo&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.nickname, _this.nickname) || other.nickname == _this.nickname)&&(identical(other.petType, _this.petType) || other.petType == _this.petType)&&(identical(other.seatNo, _this.seatNo) || other.seatNo == _this.seatNo)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.leavingAt, _this.leavingAt) || other.leavingAt == _this.leavingAt)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as MemberInfo;
  return Object.hash(runtimeType,_this.userId,_this.nickname,_this.petType,_this.seatNo,_this.role,_this.leavingAt,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as MemberInfo;
  return 'MemberInfo(userId: ${_this.userId}, nickname: ${_this.nickname}, petType: ${_this.petType}, seatNo: ${_this.seatNo}, role: ${_this.role}, leavingAt: ${_this.leavingAt}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $MemberInfoCopyWith<$Res>  {
  factory $MemberInfoCopyWith(MemberInfo value, $Res Function(MemberInfo) _then) = _$MemberInfoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "user_id", required: true, disallowNullValue: true) String userId,@JsonKey(required: true) String? nickname,@JsonKey(name: "pet_type", required: true) String? petType,@JsonKey(name: "seat_no", required: true, disallowNullValue: true, fromJson: MemberInfo._read_seatNo, toJson: MemberInfo._write_seatNo) int seatNo,@JsonKey(required: true, disallowNullValue: true, fromJson: MemberInfo._read_role, toJson: MemberInfo._write_role) MemberInfoRole role,@JsonKey(name: "leaving_at", includeIfNull: false, fromJson: MemberInfo._read_leavingAt, toJson: MemberInfo._write_leavingAt) DateTime? leavingAt,@JsonKey(readValue: MemberInfo._extras, fromJson: MemberInfo._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});




}
/// @nodoc
class _$MemberInfoCopyWithImpl<$Res>
    implements $MemberInfoCopyWith<$Res> {
  _$MemberInfoCopyWithImpl(this._self, this._then);

  final MemberInfo _self;
  final $Res Function(MemberInfo) _then;

/// Create a copy of MemberInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? nickname = freezed,Object? petType = freezed,Object? seatNo = null,Object? role = null,Object? leavingAt = freezed,Object? additionalProperties = null,}) {
  return _then(MemberInfo(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,nickname: freezed == nickname ? _self.nickname : nickname // ignore: cast_nullable_to_non_nullable
as String?,petType: freezed == petType ? _self.petType : petType // ignore: cast_nullable_to_non_nullable
as String?,seatNo: null == seatNo ? _self.seatNo : seatNo // ignore: cast_nullable_to_non_nullable
as int,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as MemberInfoRole,leavingAt: freezed == leavingAt ? _self.leavingAt : leavingAt // ignore: cast_nullable_to_non_nullable
as DateTime?,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}

}


/// Adds pattern-matching-related methods to [MemberInfo].
extension MemberInfoPatterns on MemberInfo {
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
