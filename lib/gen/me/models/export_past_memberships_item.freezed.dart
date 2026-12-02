// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'export_past_memberships_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ExportPastMembershipsItem {


/// Create a copy of ExportPastMembershipsItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportPastMembershipsItemCopyWith<ExportPastMembershipsItem> get copyWith => _$ExportPastMembershipsItemCopyWithImpl<ExportPastMembershipsItem>(this as ExportPastMembershipsItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExportPastMembershipsItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportPastMembershipsItem&&(identical(other.roomId, _this.roomId) || other.roomId == _this.roomId)&&(identical(other.joinedAt, _this.joinedAt) || other.joinedAt == _this.joinedAt)&&(identical(other.leftAt, _this.leftAt) || other.leftAt == _this.leftAt)&&(identical(other.leftReason, _this.leftReason) || other.leftReason == _this.leftReason)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as ExportPastMembershipsItem;
  return Object.hash(runtimeType,_this.roomId,_this.joinedAt,_this.leftAt,_this.leftReason,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as ExportPastMembershipsItem;
  return 'ExportPastMembershipsItem(roomId: ${_this.roomId}, joinedAt: ${_this.joinedAt}, leftAt: ${_this.leftAt}, leftReason: ${_this.leftReason}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $ExportPastMembershipsItemCopyWith<$Res>  {
  factory $ExportPastMembershipsItemCopyWith(ExportPastMembershipsItem value, $Res Function(ExportPastMembershipsItem) _then) = _$ExportPastMembershipsItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "room_id", required: true, disallowNullValue: true) String roomId,@JsonKey(name: "joined_at", required: true, disallowNullValue: true, fromJson: ExportPastMembershipsItem._read_joinedAt, toJson: ExportPastMembershipsItem._write_joinedAt) DateTime joinedAt,@JsonKey(name: "left_at", required: true, disallowNullValue: true, fromJson: ExportPastMembershipsItem._read_leftAt, toJson: ExportPastMembershipsItem._write_leftAt) DateTime leftAt,@JsonKey(name: "left_reason", required: true, disallowNullValue: true) String leftReason,@JsonKey(readValue: ExportPastMembershipsItem._extras, fromJson: ExportPastMembershipsItem._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});




}
/// @nodoc
class _$ExportPastMembershipsItemCopyWithImpl<$Res>
    implements $ExportPastMembershipsItemCopyWith<$Res> {
  _$ExportPastMembershipsItemCopyWithImpl(this._self, this._then);

  final ExportPastMembershipsItem _self;
  final $Res Function(ExportPastMembershipsItem) _then;

/// Create a copy of ExportPastMembershipsItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? roomId = null,Object? joinedAt = null,Object? leftAt = null,Object? leftReason = null,Object? additionalProperties = null,}) {
  return _then(ExportPastMembershipsItem(
roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as String,joinedAt: null == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime,leftAt: null == leftAt ? _self.leftAt : leftAt // ignore: cast_nullable_to_non_nullable
as DateTime,leftReason: null == leftReason ? _self.leftReason : leftReason // ignore: cast_nullable_to_non_nullable
as String,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}

}


/// Adds pattern-matching-related methods to [ExportPastMembershipsItem].
extension ExportPastMembershipsItemPatterns on ExportPastMembershipsItem {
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
