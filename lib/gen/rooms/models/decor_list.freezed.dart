// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'decor_list.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DecorList {


/// Create a copy of DecorList
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DecorListCopyWith<DecorList> get copyWith => _$DecorListCopyWithImpl<DecorList>(this as DecorList, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DecorList;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DecorList&&(identical(other.energyTotal, _this.energyTotal) || other.energyTotal == _this.energyTotal)&&(identical(other.nextThreshold, _this.nextThreshold) || other.nextThreshold == _this.nextThreshold)&&const DeepCollectionEquality().equals(other.items, _this.items)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as DecorList;
  return Object.hash(runtimeType,_this.energyTotal,_this.nextThreshold,const DeepCollectionEquality().hash(_this.items),const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as DecorList;
  return 'DecorList(energyTotal: ${_this.energyTotal}, nextThreshold: ${_this.nextThreshold}, items: ${_this.items}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $DecorListCopyWith<$Res>  {
  factory $DecorListCopyWith(DecorList value, $Res Function(DecorList) _then) = _$DecorListCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: "energy_total", required: true, disallowNullValue: true, fromJson: DecorList._read_energyTotal, toJson: DecorList._write_energyTotal) int energyTotal,@JsonKey(name: "next_threshold", required: true, fromJson: DecorList._read_nextThreshold, toJson: DecorList._write_nextThreshold) int? nextThreshold,@JsonKey(required: true, disallowNullValue: true) List<DecorListItem> items,@JsonKey(readValue: DecorList._extras, fromJson: DecorList._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});




}
/// @nodoc
class _$DecorListCopyWithImpl<$Res>
    implements $DecorListCopyWith<$Res> {
  _$DecorListCopyWithImpl(this._self, this._then);

  final DecorList _self;
  final $Res Function(DecorList) _then;

/// Create a copy of DecorList
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? energyTotal = null,Object? nextThreshold = freezed,Object? items = null,Object? additionalProperties = null,}) {
  return _then(DecorList(
energyTotal: null == energyTotal ? _self.energyTotal : energyTotal // ignore: cast_nullable_to_non_nullable
as int,nextThreshold: freezed == nextThreshold ? _self.nextThreshold : nextThreshold // ignore: cast_nullable_to_non_nullable
as int?,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<DecorListItem>,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}

}


/// Adds pattern-matching-related methods to [DecorList].
extension DecorListPatterns on DecorList {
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
