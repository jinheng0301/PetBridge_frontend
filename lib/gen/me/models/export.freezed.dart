// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'export.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Export {


/// Create a copy of Export
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportCopyWith<Export> get copyWith => _$ExportCopyWithImpl<Export>(this as Export, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Export;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Export&&(identical(other.schemaVersion, _this.schemaVersion) || other.schemaVersion == _this.schemaVersion)&&(identical(other.generatedAt, _this.generatedAt) || other.generatedAt == _this.generatedAt)&&const DeepCollectionEquality().equals(other.notes, _this.notes)&&(identical(other.account, _this.account) || other.account == _this.account)&&const DeepCollectionEquality().equals(other.rooms, _this.rooms)&&const DeepCollectionEquality().equals(other.pastMemberships, _this.pastMemberships)&&const DeepCollectionEquality().equals(other.inviteCodes, _this.inviteCodes)&&const DeepCollectionEquality().equals(other.checkins, _this.checkins)&&const DeepCollectionEquality().equals(other.blocks, _this.blocks)&&const DeepCollectionEquality().equals(other.reports, _this.reports)&&const DeepCollectionEquality().equals(other.devices, _this.devices)&&const DeepCollectionEquality().equals(other.messagesSent, _this.messagesSent)&&const DeepCollectionEquality().equals(other.messagesReceived, _this.messagesReceived)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as Export;
  return Object.hash(runtimeType,_this.schemaVersion,_this.generatedAt,const DeepCollectionEquality().hash(_this.notes),_this.account,const DeepCollectionEquality().hash(_this.rooms),const DeepCollectionEquality().hash(_this.pastMemberships),const DeepCollectionEquality().hash(_this.inviteCodes),const DeepCollectionEquality().hash(_this.checkins),const DeepCollectionEquality().hash(_this.blocks),const DeepCollectionEquality().hash(_this.reports),const DeepCollectionEquality().hash(_this.devices),const DeepCollectionEquality().hash(_this.messagesSent),const DeepCollectionEquality().hash(_this.messagesReceived),const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as Export;
  return 'Export(schemaVersion: ${_this.schemaVersion}, generatedAt: ${_this.generatedAt}, notes: ${_this.notes}, account: ${_this.account}, rooms: ${_this.rooms}, pastMemberships: ${_this.pastMemberships}, inviteCodes: ${_this.inviteCodes}, checkins: ${_this.checkins}, blocks: ${_this.blocks}, reports: ${_this.reports}, devices: ${_this.devices}, messagesSent: ${_this.messagesSent}, messagesReceived: ${_this.messagesReceived}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $ExportCopyWith<$Res>  {
  factory $ExportCopyWith(Export value, $Res Function(Export) _then) = _$ExportCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "schema_version", required: true, disallowNullValue: true, fromJson: Export._read_schemaVersion, toJson: Export._write_schemaVersion) ExportSchemaVersion schemaVersion,@JsonKey(name: "generated_at", required: true, disallowNullValue: true, fromJson: Export._read_generatedAt, toJson: Export._write_generatedAt) DateTime generatedAt,@JsonKey(required: true, disallowNullValue: true) Map<String, String> notes,@JsonKey(required: true, disallowNullValue: true) ExportAccount account,@JsonKey(required: true, disallowNullValue: true) List<ExportRoomsItem> rooms,@JsonKey(name: "past_memberships", required: true, disallowNullValue: true) List<ExportPastMembershipsItem> pastMemberships,@JsonKey(name: "invite_codes", required: true, disallowNullValue: true) List<ExportInviteCodesItem> inviteCodes,@JsonKey(required: true, disallowNullValue: true) List<ExportCheckinsItem> checkins,@JsonKey(required: true, disallowNullValue: true) List<ExportBlocksItem> blocks,@JsonKey(required: true, disallowNullValue: true) List<ExportReportsItem> reports,@JsonKey(required: true, disallowNullValue: true) List<ExportDevicesItem> devices,@JsonKey(name: "messages_sent", required: true, disallowNullValue: true) List<ExportMessagesSentItem> messagesSent,@JsonKey(name: "messages_received", required: true, disallowNullValue: true) List<ExportMessagesReceivedItem> messagesReceived,@JsonKey(readValue: Export._extras, fromJson: Export._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$ExportAccountCopyWith<$Res> get account;

}
/// @nodoc
class _$ExportCopyWithImpl<$Res>
    implements $ExportCopyWith<$Res> {
  _$ExportCopyWithImpl(this._self, this._then);

  final Export _self;
  final $Res Function(Export) _then;

/// Create a copy of Export
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? schemaVersion = null,Object? generatedAt = null,Object? notes = null,Object? account = null,Object? rooms = null,Object? pastMemberships = null,Object? inviteCodes = null,Object? checkins = null,Object? blocks = null,Object? reports = null,Object? devices = null,Object? messagesSent = null,Object? messagesReceived = null,Object? additionalProperties = null,}) {
  return _then(Export(
schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as ExportSchemaVersion,generatedAt: null == generatedAt ? _self.generatedAt : generatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as Map<String, String>,account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as ExportAccount,rooms: null == rooms ? _self.rooms : rooms // ignore: cast_nullable_to_non_nullable
as List<ExportRoomsItem>,pastMemberships: null == pastMemberships ? _self.pastMemberships : pastMemberships // ignore: cast_nullable_to_non_nullable
as List<ExportPastMembershipsItem>,inviteCodes: null == inviteCodes ? _self.inviteCodes : inviteCodes // ignore: cast_nullable_to_non_nullable
as List<ExportInviteCodesItem>,checkins: null == checkins ? _self.checkins : checkins // ignore: cast_nullable_to_non_nullable
as List<ExportCheckinsItem>,blocks: null == blocks ? _self.blocks : blocks // ignore: cast_nullable_to_non_nullable
as List<ExportBlocksItem>,reports: null == reports ? _self.reports : reports // ignore: cast_nullable_to_non_nullable
as List<ExportReportsItem>,devices: null == devices ? _self.devices : devices // ignore: cast_nullable_to_non_nullable
as List<ExportDevicesItem>,messagesSent: null == messagesSent ? _self.messagesSent : messagesSent // ignore: cast_nullable_to_non_nullable
as List<ExportMessagesSentItem>,messagesReceived: null == messagesReceived ? _self.messagesReceived : messagesReceived // ignore: cast_nullable_to_non_nullable
as List<ExportMessagesReceivedItem>,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of Export
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ExportAccountCopyWith<$Res> get account {
  
  return $ExportAccountCopyWith<$Res>(_self.account, (value) {
    return _then(_self.copyWith(account: value));
  });
}
}


/// Adds pattern-matching-related methods to [Export].
extension ExportPatterns on Export {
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
