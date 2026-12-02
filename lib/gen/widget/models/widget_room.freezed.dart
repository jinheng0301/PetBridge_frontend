// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'widget_room.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WidgetRoom {


/// Create a copy of WidgetRoom
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WidgetRoomCopyWith<WidgetRoom> get copyWith => _$WidgetRoomCopyWithImpl<WidgetRoom>(this as WidgetRoom, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WidgetRoom;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WidgetRoom&&(identical(other.roomId, _this.roomId) || other.roomId == _this.roomId)&&(identical(other.isOwn, _this.isOwn) || other.isOwn == _this.isOwn)&&const DeepCollectionEquality().equals(other.members, _this.members)&&(identical(other.latestLetter, _this.latestLetter) || other.latestLetter == _this.latestLetter)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as WidgetRoom;
  return Object.hash(runtimeType,_this.roomId,_this.isOwn,const DeepCollectionEquality().hash(_this.members),_this.latestLetter,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as WidgetRoom;
  return 'WidgetRoom(roomId: ${_this.roomId}, isOwn: ${_this.isOwn}, members: ${_this.members}, latestLetter: ${_this.latestLetter}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $WidgetRoomCopyWith<$Res>  {
  factory $WidgetRoomCopyWith(WidgetRoom value, $Res Function(WidgetRoom) _then) = _$WidgetRoomCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "room_id", required: true, disallowNullValue: true) String roomId,@JsonKey(name: "is_own", required: true, disallowNullValue: true) bool isOwn,@JsonKey(required: true, disallowNullValue: true) List<WidgetMember> members,@JsonKey(name: "latest_letter", required: true) WidgetRoomLatestLetter? latestLetter,@JsonKey(readValue: WidgetRoom._extras, fromJson: WidgetRoom._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$WidgetRoomLatestLetterCopyWith<$Res>? get latestLetter;

}
/// @nodoc
class _$WidgetRoomCopyWithImpl<$Res>
    implements $WidgetRoomCopyWith<$Res> {
  _$WidgetRoomCopyWithImpl(this._self, this._then);

  final WidgetRoom _self;
  final $Res Function(WidgetRoom) _then;

/// Create a copy of WidgetRoom
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? roomId = null,Object? isOwn = null,Object? members = null,Object? latestLetter = freezed,Object? additionalProperties = null,}) {
  return _then(WidgetRoom(
roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as String,isOwn: null == isOwn ? _self.isOwn : isOwn // ignore: cast_nullable_to_non_nullable
as bool,members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as List<WidgetMember>,latestLetter: freezed == latestLetter ? _self.latestLetter : latestLetter // ignore: cast_nullable_to_non_nullable
as WidgetRoomLatestLetter?,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of WidgetRoom
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WidgetRoomLatestLetterCopyWith<$Res>? get latestLetter {
    if (_self.latestLetter == null) {
    return null;
  }

  return $WidgetRoomLatestLetterCopyWith<$Res>(_self.latestLetter!, (value) {
    return _then(_self.copyWith(latestLetter: value));
  });
}
}


/// Adds pattern-matching-related methods to [WidgetRoom].
extension WidgetRoomPatterns on WidgetRoom {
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
