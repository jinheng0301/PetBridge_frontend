// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'export_rooms_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ExportRoomsItem {


/// Create a copy of ExportRoomsItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportRoomsItemCopyWith<ExportRoomsItem> get copyWith => _$ExportRoomsItemCopyWithImpl<ExportRoomsItem>(this as ExportRoomsItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExportRoomsItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportRoomsItem&&(identical(other.roomId, _this.roomId) || other.roomId == _this.roomId)&&(identical(other.isOwner, _this.isOwner) || other.isOwner == _this.isOwner)&&(identical(other.joinedAt, _this.joinedAt) || other.joinedAt == _this.joinedAt)&&(identical(other.energy, _this.energy) || other.energy == _this.energy)&&const DeepCollectionEquality().equals(other.decor, _this.decor)&&const DeepCollectionEquality().equals(other.members, _this.members)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as ExportRoomsItem;
  return Object.hash(runtimeType,_this.roomId,_this.isOwner,_this.joinedAt,_this.energy,const DeepCollectionEquality().hash(_this.decor),const DeepCollectionEquality().hash(_this.members),const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as ExportRoomsItem;
  return 'ExportRoomsItem(roomId: ${_this.roomId}, isOwner: ${_this.isOwner}, joinedAt: ${_this.joinedAt}, energy: ${_this.energy}, decor: ${_this.decor}, members: ${_this.members}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $ExportRoomsItemCopyWith<$Res>  {
  factory $ExportRoomsItemCopyWith(ExportRoomsItem value, $Res Function(ExportRoomsItem) _then) = _$ExportRoomsItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "room_id", required: true, disallowNullValue: true) String roomId,@JsonKey(name: "is_owner", required: true, disallowNullValue: true) bool isOwner,@JsonKey(name: "joined_at", required: true, disallowNullValue: true, fromJson: ExportRoomsItem._read_joinedAt, toJson: ExportRoomsItem._write_joinedAt) DateTime joinedAt,@JsonKey(required: true, disallowNullValue: true, fromJson: ExportRoomsItem._read_energy, toJson: ExportRoomsItem._write_energy) int energy,@JsonKey(required: true, disallowNullValue: true) List<String> decor,@JsonKey(required: true, disallowNullValue: true) List<ExportRoomsItemMembersItem> members,@JsonKey(readValue: ExportRoomsItem._extras, fromJson: ExportRoomsItem._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});




}
/// @nodoc
class _$ExportRoomsItemCopyWithImpl<$Res>
    implements $ExportRoomsItemCopyWith<$Res> {
  _$ExportRoomsItemCopyWithImpl(this._self, this._then);

  final ExportRoomsItem _self;
  final $Res Function(ExportRoomsItem) _then;

/// Create a copy of ExportRoomsItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? roomId = null,Object? isOwner = null,Object? joinedAt = null,Object? energy = null,Object? decor = null,Object? members = null,Object? additionalProperties = null,}) {
  return _then(ExportRoomsItem(
roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as String,isOwner: null == isOwner ? _self.isOwner : isOwner // ignore: cast_nullable_to_non_nullable
as bool,joinedAt: null == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime,energy: null == energy ? _self.energy : energy // ignore: cast_nullable_to_non_nullable
as int,decor: null == decor ? _self.decor : decor // ignore: cast_nullable_to_non_nullable
as List<String>,members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as List<ExportRoomsItemMembersItem>,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}

}


/// Adds pattern-matching-related methods to [ExportRoomsItem].
extension ExportRoomsItemPatterns on ExportRoomsItem {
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
