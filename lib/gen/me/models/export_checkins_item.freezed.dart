// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'export_checkins_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ExportCheckinsItem {


/// Create a copy of ExportCheckinsItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportCheckinsItemCopyWith<ExportCheckinsItem> get copyWith => _$ExportCheckinsItemCopyWithImpl<ExportCheckinsItem>(this as ExportCheckinsItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExportCheckinsItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportCheckinsItem&&(identical(other.roomId, _this.roomId) || other.roomId == _this.roomId)&&(identical(other.localDay, _this.localDay) || other.localDay == _this.localDay)&&(identical(other.energy, _this.energy) || other.energy == _this.energy)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as ExportCheckinsItem;
  return Object.hash(runtimeType,_this.roomId,_this.localDay,_this.energy,_this.createdAt,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as ExportCheckinsItem;
  return 'ExportCheckinsItem(roomId: ${_this.roomId}, localDay: ${_this.localDay}, energy: ${_this.energy}, createdAt: ${_this.createdAt}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $ExportCheckinsItemCopyWith<$Res>  {
  factory $ExportCheckinsItemCopyWith(ExportCheckinsItem value, $Res Function(ExportCheckinsItem) _then) = _$ExportCheckinsItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "room_id", required: true, disallowNullValue: true) String roomId,@JsonKey(name: "local_day", required: true, disallowNullValue: true) String localDay,@JsonKey(required: true, disallowNullValue: true, fromJson: ExportCheckinsItem._read_energy, toJson: ExportCheckinsItem._write_energy) int energy,@JsonKey(name: "created_at", required: true, disallowNullValue: true, fromJson: ExportCheckinsItem._read_createdAt, toJson: ExportCheckinsItem._write_createdAt) DateTime createdAt,@JsonKey(readValue: ExportCheckinsItem._extras, fromJson: ExportCheckinsItem._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});




}
/// @nodoc
class _$ExportCheckinsItemCopyWithImpl<$Res>
    implements $ExportCheckinsItemCopyWith<$Res> {
  _$ExportCheckinsItemCopyWithImpl(this._self, this._then);

  final ExportCheckinsItem _self;
  final $Res Function(ExportCheckinsItem) _then;

/// Create a copy of ExportCheckinsItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? roomId = null,Object? localDay = null,Object? energy = null,Object? createdAt = null,Object? additionalProperties = null,}) {
  return _then(ExportCheckinsItem(
roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as String,localDay: null == localDay ? _self.localDay : localDay // ignore: cast_nullable_to_non_nullable
as String,energy: null == energy ? _self.energy : energy // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}

}


/// Adds pattern-matching-related methods to [ExportCheckinsItem].
extension ExportCheckinsItemPatterns on ExportCheckinsItem {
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
