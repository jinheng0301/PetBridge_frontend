// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'export_invite_codes_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ExportInviteCodesItem {


/// Create a copy of ExportInviteCodesItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportInviteCodesItemCopyWith<ExportInviteCodesItem> get copyWith => _$ExportInviteCodesItemCopyWithImpl<ExportInviteCodesItem>(this as ExportInviteCodesItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExportInviteCodesItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportInviteCodesItem&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.issuedAt, _this.issuedAt) || other.issuedAt == _this.issuedAt)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.used, _this.used) || other.used == _this.used)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as ExportInviteCodesItem;
  return Object.hash(runtimeType,_this.code,_this.source,_this.status,_this.issuedAt,_this.expiresAt,_this.used,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as ExportInviteCodesItem;
  return 'ExportInviteCodesItem(code: ${_this.code}, source: ${_this.source}, status: ${_this.status}, issuedAt: ${_this.issuedAt}, expiresAt: ${_this.expiresAt}, used: ${_this.used}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $ExportInviteCodesItemCopyWith<$Res>  {
  factory $ExportInviteCodesItemCopyWith(ExportInviteCodesItem value, $Res Function(ExportInviteCodesItem) _then) = _$ExportInviteCodesItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true) String code,@JsonKey(required: true, disallowNullValue: true) String source,@JsonKey(required: true, disallowNullValue: true) String status,@JsonKey(name: "issued_at", required: true, disallowNullValue: true, fromJson: ExportInviteCodesItem._read_issuedAt, toJson: ExportInviteCodesItem._write_issuedAt) DateTime issuedAt,@JsonKey(name: "expires_at", required: true, disallowNullValue: true, fromJson: ExportInviteCodesItem._read_expiresAt, toJson: ExportInviteCodesItem._write_expiresAt) DateTime expiresAt,@JsonKey(required: true, disallowNullValue: true) bool used,@JsonKey(readValue: ExportInviteCodesItem._extras, fromJson: ExportInviteCodesItem._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});




}
/// @nodoc
class _$ExportInviteCodesItemCopyWithImpl<$Res>
    implements $ExportInviteCodesItemCopyWith<$Res> {
  _$ExportInviteCodesItemCopyWithImpl(this._self, this._then);

  final ExportInviteCodesItem _self;
  final $Res Function(ExportInviteCodesItem) _then;

/// Create a copy of ExportInviteCodesItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? source = null,Object? status = null,Object? issuedAt = null,Object? expiresAt = null,Object? used = null,Object? additionalProperties = null,}) {
  return _then(ExportInviteCodesItem(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,issuedAt: null == issuedAt ? _self.issuedAt : issuedAt // ignore: cast_nullable_to_non_nullable
as DateTime,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,used: null == used ? _self.used : used // ignore: cast_nullable_to_non_nullable
as bool,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}

}


/// Adds pattern-matching-related methods to [ExportInviteCodesItem].
extension ExportInviteCodesItemPatterns on ExportInviteCodesItem {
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
