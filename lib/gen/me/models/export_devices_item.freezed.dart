// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'export_devices_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ExportDevicesItem {


/// Create a copy of ExportDevicesItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportDevicesItemCopyWith<ExportDevicesItem> get copyWith => _$ExportDevicesItemCopyWithImpl<ExportDevicesItem>(this as ExportDevicesItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ExportDevicesItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportDevicesItem&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.locale, _this.locale) || other.locale == _this.locale)&&(identical(other.widgetInstalled, _this.widgetInstalled) || other.widgetInstalled == _this.widgetInstalled)&&(identical(other.lastSeenAt, _this.lastSeenAt) || other.lastSeenAt == _this.lastSeenAt)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as ExportDevicesItem;
  return Object.hash(runtimeType,_this.platform,_this.locale,_this.widgetInstalled,_this.lastSeenAt,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as ExportDevicesItem;
  return 'ExportDevicesItem(platform: ${_this.platform}, locale: ${_this.locale}, widgetInstalled: ${_this.widgetInstalled}, lastSeenAt: ${_this.lastSeenAt}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $ExportDevicesItemCopyWith<$Res>  {
  factory $ExportDevicesItemCopyWith(ExportDevicesItem value, $Res Function(ExportDevicesItem) _then) = _$ExportDevicesItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true) String platform,@JsonKey(includeIfNull: false) String? locale,@JsonKey(name: "widget_installed", required: true, disallowNullValue: true) bool widgetInstalled,@JsonKey(name: "last_seen_at", includeIfNull: false, fromJson: ExportDevicesItem._read_lastSeenAt, toJson: ExportDevicesItem._write_lastSeenAt) DateTime? lastSeenAt,@JsonKey(readValue: ExportDevicesItem._extras, fromJson: ExportDevicesItem._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});




}
/// @nodoc
class _$ExportDevicesItemCopyWithImpl<$Res>
    implements $ExportDevicesItemCopyWith<$Res> {
  _$ExportDevicesItemCopyWithImpl(this._self, this._then);

  final ExportDevicesItem _self;
  final $Res Function(ExportDevicesItem) _then;

/// Create a copy of ExportDevicesItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? platform = null,Object? locale = freezed,Object? widgetInstalled = null,Object? lastSeenAt = freezed,Object? additionalProperties = null,}) {
  return _then(ExportDevicesItem(
platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as String,locale: freezed == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String?,widgetInstalled: null == widgetInstalled ? _self.widgetInstalled : widgetInstalled // ignore: cast_nullable_to_non_nullable
as bool,lastSeenAt: freezed == lastSeenAt ? _self.lastSeenAt : lastSeenAt // ignore: cast_nullable_to_non_nullable
as DateTime?,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}

}


/// Adds pattern-matching-related methods to [ExportDevicesItem].
extension ExportDevicesItemPatterns on ExportDevicesItem {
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
