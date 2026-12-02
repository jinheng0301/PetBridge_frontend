// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'export_rooms_item_members_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ExportRoomsItemMembersItem {


/// Create a copy of ExportRoomsItemMembersItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportRoomsItemMembersItemCopyWith<ExportRoomsItemMembersItem> get copyWith => _$ExportRoomsItemMembersItemCopyWithImpl<ExportRoomsItemMembersItem>(this as ExportRoomsItemMembersItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExportRoomsItemMembersItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportRoomsItemMembersItem&&(identical(other.nickname, _this.nickname) || other.nickname == _this.nickname)&&(identical(other.petType, _this.petType) || other.petType == _this.petType)&&(identical(other.role, _this.role) || other.role == _this.role)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as ExportRoomsItemMembersItem;
  return Object.hash(runtimeType,_this.nickname,_this.petType,_this.role,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as ExportRoomsItemMembersItem;
  return 'ExportRoomsItemMembersItem(nickname: ${_this.nickname}, petType: ${_this.petType}, role: ${_this.role}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $ExportRoomsItemMembersItemCopyWith<$Res>  {
  factory $ExportRoomsItemMembersItemCopyWith(ExportRoomsItemMembersItem value, $Res Function(ExportRoomsItemMembersItem) _then) = _$ExportRoomsItemMembersItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(includeIfNull: false) String? nickname,@JsonKey(name: "pet_type", includeIfNull: false) String? petType,@JsonKey(required: true, disallowNullValue: true) String role,@JsonKey(readValue: ExportRoomsItemMembersItem._extras, fromJson: ExportRoomsItemMembersItem._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});




}
/// @nodoc
class _$ExportRoomsItemMembersItemCopyWithImpl<$Res>
    implements $ExportRoomsItemMembersItemCopyWith<$Res> {
  _$ExportRoomsItemMembersItemCopyWithImpl(this._self, this._then);

  final ExportRoomsItemMembersItem _self;
  final $Res Function(ExportRoomsItemMembersItem) _then;

/// Create a copy of ExportRoomsItemMembersItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? nickname = freezed,Object? petType = freezed,Object? role = null,Object? additionalProperties = null,}) {
  return _then(ExportRoomsItemMembersItem(
nickname: freezed == nickname ? _self.nickname : nickname // ignore: cast_nullable_to_non_nullable
as String?,petType: freezed == petType ? _self.petType : petType // ignore: cast_nullable_to_non_nullable
as String?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}

}


/// Adds pattern-matching-related methods to [ExportRoomsItemMembersItem].
extension ExportRoomsItemMembersItemPatterns on ExportRoomsItemMembersItem {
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
