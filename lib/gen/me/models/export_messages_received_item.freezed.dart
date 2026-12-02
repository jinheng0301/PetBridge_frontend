// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'export_messages_received_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ExportMessagesReceivedItem {


/// Create a copy of ExportMessagesReceivedItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportMessagesReceivedItemCopyWith<ExportMessagesReceivedItem> get copyWith => _$ExportMessagesReceivedItemCopyWithImpl<ExportMessagesReceivedItem>(this as ExportMessagesReceivedItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExportMessagesReceivedItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportMessagesReceivedItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.roomId, _this.roomId) || other.roomId == _this.roomId)&&(identical(other.scope, _this.scope) || other.scope == _this.scope)&&(identical(other.senderNickname, _this.senderNickname) || other.senderNickname == _this.senderNickname)&&(identical(other.senderDeleted, _this.senderDeleted) || other.senderDeleted == _this.senderDeleted)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.phraseId, _this.phraseId) || other.phraseId == _this.phraseId)&&(identical(other.srcLang, _this.srcLang) || other.srcLang == _this.srcLang)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.targetLang, _this.targetLang) || other.targetLang == _this.targetLang)&&(identical(other.translation, _this.translation) || other.translation == _this.translation)&&(identical(other.polished, _this.polished) || other.polished == _this.polished)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as ExportMessagesReceivedItem;
  return Object.hash(runtimeType,_this.id,_this.createdAt,_this.roomId,_this.scope,_this.senderNickname,_this.senderDeleted,_this.kind,_this.phraseId,_this.srcLang,_this.body,_this.targetLang,_this.translation,_this.polished,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as ExportMessagesReceivedItem;
  return 'ExportMessagesReceivedItem(id: ${_this.id}, createdAt: ${_this.createdAt}, roomId: ${_this.roomId}, scope: ${_this.scope}, senderNickname: ${_this.senderNickname}, senderDeleted: ${_this.senderDeleted}, kind: ${_this.kind}, phraseId: ${_this.phraseId}, srcLang: ${_this.srcLang}, body: ${_this.body}, targetLang: ${_this.targetLang}, translation: ${_this.translation}, polished: ${_this.polished}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $ExportMessagesReceivedItemCopyWith<$Res>  {
  factory $ExportMessagesReceivedItemCopyWith(ExportMessagesReceivedItem value, $Res Function(ExportMessagesReceivedItem) _then) = _$ExportMessagesReceivedItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true) String id,@JsonKey(name: "created_at", required: true, disallowNullValue: true, fromJson: ExportMessagesReceivedItem._read_createdAt, toJson: ExportMessagesReceivedItem._write_createdAt) DateTime createdAt,@JsonKey(name: "room_id", required: true, disallowNullValue: true) String roomId,@JsonKey(required: true, disallowNullValue: true, fromJson: ExportMessagesReceivedItem._read_scope, toJson: ExportMessagesReceivedItem._write_scope) ExportMessagesReceivedItemScope scope,@JsonKey(name: "sender_nickname", includeIfNull: false) String? senderNickname,@JsonKey(name: "sender_deleted", required: true, disallowNullValue: true) bool senderDeleted,@JsonKey(required: true, disallowNullValue: true, fromJson: ExportMessagesReceivedItem._read_kind, toJson: ExportMessagesReceivedItem._write_kind) ExportMessagesReceivedItemKind kind,@JsonKey(name: "phrase_id", includeIfNull: false) String? phraseId,@JsonKey(name: "src_lang", required: true, disallowNullValue: true) String srcLang,@JsonKey(required: true, disallowNullValue: true) String body,@JsonKey(name: "target_lang", required: true, disallowNullValue: true) String targetLang,@JsonKey(includeIfNull: false) String? translation,@JsonKey(includeIfNull: false) String? polished,@JsonKey(readValue: ExportMessagesReceivedItem._extras, fromJson: ExportMessagesReceivedItem._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});




}
/// @nodoc
class _$ExportMessagesReceivedItemCopyWithImpl<$Res>
    implements $ExportMessagesReceivedItemCopyWith<$Res> {
  _$ExportMessagesReceivedItemCopyWithImpl(this._self, this._then);

  final ExportMessagesReceivedItem _self;
  final $Res Function(ExportMessagesReceivedItem) _then;

/// Create a copy of ExportMessagesReceivedItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? createdAt = null,Object? roomId = null,Object? scope = null,Object? senderNickname = freezed,Object? senderDeleted = null,Object? kind = null,Object? phraseId = freezed,Object? srcLang = null,Object? body = null,Object? targetLang = null,Object? translation = freezed,Object? polished = freezed,Object? additionalProperties = null,}) {
  return _then(ExportMessagesReceivedItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as String,scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as ExportMessagesReceivedItemScope,senderNickname: freezed == senderNickname ? _self.senderNickname : senderNickname // ignore: cast_nullable_to_non_nullable
as String?,senderDeleted: null == senderDeleted ? _self.senderDeleted : senderDeleted // ignore: cast_nullable_to_non_nullable
as bool,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ExportMessagesReceivedItemKind,phraseId: freezed == phraseId ? _self.phraseId : phraseId // ignore: cast_nullable_to_non_nullable
as String?,srcLang: null == srcLang ? _self.srcLang : srcLang // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,targetLang: null == targetLang ? _self.targetLang : targetLang // ignore: cast_nullable_to_non_nullable
as String,translation: freezed == translation ? _self.translation : translation // ignore: cast_nullable_to_non_nullable
as String?,polished: freezed == polished ? _self.polished : polished // ignore: cast_nullable_to_non_nullable
as String?,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}

}


/// Adds pattern-matching-related methods to [ExportMessagesReceivedItem].
extension ExportMessagesReceivedItemPatterns on ExportMessagesReceivedItem {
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
