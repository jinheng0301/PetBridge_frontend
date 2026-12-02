// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'widget_room_latest_letter.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WidgetRoomLatestLetter {


/// Create a copy of WidgetRoomLatestLetter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WidgetRoomLatestLetterCopyWith<WidgetRoomLatestLetter> get copyWith => _$WidgetRoomLatestLetterCopyWithImpl<WidgetRoomLatestLetter>(this as WidgetRoomLatestLetter, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WidgetRoomLatestLetter;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WidgetRoomLatestLetter&&(identical(other.fromNickname, _this.fromNickname) || other.fromNickname == _this.fromNickname)&&(identical(other.scope, _this.scope) || other.scope == _this.scope)&&(identical(other.sentAt, _this.sentAt) || other.sentAt == _this.sentAt)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as WidgetRoomLatestLetter;
  return Object.hash(runtimeType,_this.fromNickname,_this.scope,_this.sentAt,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as WidgetRoomLatestLetter;
  return 'WidgetRoomLatestLetter(fromNickname: ${_this.fromNickname}, scope: ${_this.scope}, sentAt: ${_this.sentAt}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $WidgetRoomLatestLetterCopyWith<$Res>  {
  factory $WidgetRoomLatestLetterCopyWith(WidgetRoomLatestLetter value, $Res Function(WidgetRoomLatestLetter) _then) = _$WidgetRoomLatestLetterCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "from_nickname", required: true) String? fromNickname,@JsonKey(required: true, disallowNullValue: true, fromJson: WidgetRoomLatestLetter._read_scope, toJson: WidgetRoomLatestLetter._write_scope) WidgetRoomLatestLetterScope scope,@JsonKey(name: "sent_at", required: true, disallowNullValue: true, fromJson: WidgetRoomLatestLetter._read_sentAt, toJson: WidgetRoomLatestLetter._write_sentAt) DateTime sentAt,@JsonKey(readValue: WidgetRoomLatestLetter._extras, fromJson: WidgetRoomLatestLetter._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});




}
/// @nodoc
class _$WidgetRoomLatestLetterCopyWithImpl<$Res>
    implements $WidgetRoomLatestLetterCopyWith<$Res> {
  _$WidgetRoomLatestLetterCopyWithImpl(this._self, this._then);

  final WidgetRoomLatestLetter _self;
  final $Res Function(WidgetRoomLatestLetter) _then;

/// Create a copy of WidgetRoomLatestLetter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fromNickname = freezed,Object? scope = null,Object? sentAt = null,Object? additionalProperties = null,}) {
  return _then(WidgetRoomLatestLetter(
fromNickname: freezed == fromNickname ? _self.fromNickname : fromNickname // ignore: cast_nullable_to_non_nullable
as String?,scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as WidgetRoomLatestLetterScope,sentAt: null == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as DateTime,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}

}


/// Adds pattern-matching-related methods to [WidgetRoomLatestLetter].
extension WidgetRoomLatestLetterPatterns on WidgetRoomLatestLetter {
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
