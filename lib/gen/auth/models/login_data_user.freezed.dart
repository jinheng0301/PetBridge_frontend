// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'login_data_user.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LoginDataUser {


/// Create a copy of LoginDataUser
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoginDataUserCopyWith<LoginDataUser> get copyWith => _$LoginDataUserCopyWithImpl<LoginDataUser>(this as LoginDataUser, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LoginDataUser;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoginDataUser&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.onboarded, _this.onboarded) || other.onboarded == _this.onboarded)&&(identical(other.accountState, _this.accountState) || other.accountState == _this.accountState)&&(identical(other.deleteAfter, _this.deleteAfter) || other.deleteAfter == _this.deleteAfter)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as LoginDataUser;
  return Object.hash(runtimeType,_this.id,_this.onboarded,_this.accountState,_this.deleteAfter,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as LoginDataUser;
  return 'LoginDataUser(id: ${_this.id}, onboarded: ${_this.onboarded}, accountState: ${_this.accountState}, deleteAfter: ${_this.deleteAfter}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $LoginDataUserCopyWith<$Res>  {
  factory $LoginDataUserCopyWith(LoginDataUser value, $Res Function(LoginDataUser) _then) = _$LoginDataUserCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true) String id,@JsonKey(required: true, disallowNullValue: true) bool onboarded,@JsonKey(name: "account_state", required: true, disallowNullValue: true, fromJson: LoginDataUser._read_accountState, toJson: LoginDataUser._write_accountState) AccountState accountState,@JsonKey(name: "delete_after", required: true, fromJson: LoginDataUser._read_deleteAfter, toJson: LoginDataUser._write_deleteAfter) DateTime? deleteAfter,@JsonKey(readValue: LoginDataUser._extras, fromJson: LoginDataUser._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});




}
/// @nodoc
class _$LoginDataUserCopyWithImpl<$Res>
    implements $LoginDataUserCopyWith<$Res> {
  _$LoginDataUserCopyWithImpl(this._self, this._then);

  final LoginDataUser _self;
  final $Res Function(LoginDataUser) _then;

/// Create a copy of LoginDataUser
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? onboarded = null,Object? accountState = null,Object? deleteAfter = freezed,Object? additionalProperties = null,}) {
  return _then(LoginDataUser(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,onboarded: null == onboarded ? _self.onboarded : onboarded // ignore: cast_nullable_to_non_nullable
as bool,accountState: null == accountState ? _self.accountState : accountState // ignore: cast_nullable_to_non_nullable
as AccountState,deleteAfter: freezed == deleteAfter ? _self.deleteAfter : deleteAfter // ignore: cast_nullable_to_non_nullable
as DateTime?,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}

}


/// Adds pattern-matching-related methods to [LoginDataUser].
extension LoginDataUserPatterns on LoginDataUser {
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
