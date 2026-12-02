// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'export_messages_sent_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ExportMessagesSentItem {


/// Create a copy of ExportMessagesSentItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportMessagesSentItemCopyWith<ExportMessagesSentItem> get copyWith => _$ExportMessagesSentItemCopyWithImpl<ExportMessagesSentItem>(this as ExportMessagesSentItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExportMessagesSentItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportMessagesSentItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.roomId, _this.roomId) || other.roomId == _this.roomId)&&(identical(other.scope, _this.scope) || other.scope == _this.scope)&&(identical(other.toNickname, _this.toNickname) || other.toNickname == _this.toNickname)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.phraseId, _this.phraseId) || other.phraseId == _this.phraseId)&&(identical(other.srcLang, _this.srcLang) || other.srcLang == _this.srcLang)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.polishRequested, _this.polishRequested) || other.polishRequested == _this.polishRequested)&&(identical(other.removed, _this.removed) || other.removed == _this.removed)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as ExportMessagesSentItem;
  return Object.hash(runtimeType,_this.id,_this.createdAt,_this.roomId,_this.scope,_this.toNickname,_this.kind,_this.phraseId,_this.srcLang,_this.body,_this.polishRequested,_this.removed,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as ExportMessagesSentItem;
  return 'ExportMessagesSentItem(id: ${_this.id}, createdAt: ${_this.createdAt}, roomId: ${_this.roomId}, scope: ${_this.scope}, toNickname: ${_this.toNickname}, kind: ${_this.kind}, phraseId: ${_this.phraseId}, srcLang: ${_this.srcLang}, body: ${_this.body}, polishRequested: ${_this.polishRequested}, removed: ${_this.removed}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $ExportMessagesSentItemCopyWith<$Res>  {
  factory $ExportMessagesSentItemCopyWith(ExportMessagesSentItem value, $Res Function(ExportMessagesSentItem) _then) = _$ExportMessagesSentItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true) String id,@JsonKey(name: "created_at", required: true, disallowNullValue: true, fromJson: ExportMessagesSentItem._read_createdAt, toJson: ExportMessagesSentItem._write_createdAt) DateTime createdAt,@JsonKey(name: "room_id", required: true, disallowNullValue: true) String roomId,@JsonKey(required: true, disallowNullValue: true, fromJson: ExportMessagesSentItem._read_scope, toJson: ExportMessagesSentItem._write_scope) ExportMessagesSentItemScope scope,@JsonKey(name: "to_nickname", includeIfNull: false) String? toNickname,@JsonKey(required: true, disallowNullValue: true, fromJson: ExportMessagesSentItem._read_kind, toJson: ExportMessagesSentItem._write_kind) ExportMessagesSentItemKind kind,@JsonKey(name: "phrase_id", includeIfNull: false) String? phraseId,@JsonKey(name: "src_lang", required: true, disallowNullValue: true) String srcLang,@JsonKey(required: true, disallowNullValue: true) String body,@JsonKey(name: "polish_requested", required: true, disallowNullValue: true) bool polishRequested,@JsonKey(required: true, disallowNullValue: true) bool removed,@JsonKey(readValue: ExportMessagesSentItem._extras, fromJson: ExportMessagesSentItem._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});




}
/// @nodoc
class _$ExportMessagesSentItemCopyWithImpl<$Res>
    implements $ExportMessagesSentItemCopyWith<$Res> {
  _$ExportMessagesSentItemCopyWithImpl(this._self, this._then);

  final ExportMessagesSentItem _self;
  final $Res Function(ExportMessagesSentItem) _then;

/// Create a copy of ExportMessagesSentItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? createdAt = null,Object? roomId = null,Object? scope = null,Object? toNickname = freezed,Object? kind = null,Object? phraseId = freezed,Object? srcLang = null,Object? body = null,Object? polishRequested = null,Object? removed = null,Object? additionalProperties = null,}) {
  return _then(ExportMessagesSentItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as String,scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as ExportMessagesSentItemScope,toNickname: freezed == toNickname ? _self.toNickname : toNickname // ignore: cast_nullable_to_non_nullable
as String?,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ExportMessagesSentItemKind,phraseId: freezed == phraseId ? _self.phraseId : phraseId // ignore: cast_nullable_to_non_nullable
as String?,srcLang: null == srcLang ? _self.srcLang : srcLang // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,polishRequested: null == polishRequested ? _self.polishRequested : polishRequested // ignore: cast_nullable_to_non_nullable
as bool,removed: null == removed ? _self.removed : removed // ignore: cast_nullable_to_non_nullable
as bool,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}

}


/// Adds pattern-matching-related methods to [ExportMessagesSentItem].
extension ExportMessagesSentItemPatterns on ExportMessagesSentItem {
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
