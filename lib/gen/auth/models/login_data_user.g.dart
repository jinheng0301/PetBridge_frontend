// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_data_user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoginDataUser _$LoginDataUserFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'onboarded', 'account_state', 'delete_after'],
    disallowNullValues: const ['id', 'onboarded', 'account_state'],
  );
  return LoginDataUser(
    id: json['id'] as String,
    onboarded: json['onboarded'] as bool,
    accountState: LoginDataUser._read_accountState(json['account_state']),
    deleteAfter: LoginDataUser._read_deleteAfter(json['delete_after']),
    additionalProperties:
        LoginDataUser._extras(json, 'additionalProperties') == null
        ? const {}
        : LoginDataUser._readExtras(
            LoginDataUser._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$LoginDataUserToJson(
  LoginDataUser instance,
) => <String, dynamic>{
  'id': instance.id,
  'onboarded': instance.onboarded,
  'account_state': ?LoginDataUser._write_accountState(instance.accountState),
  'delete_after': LoginDataUser._write_deleteAfter(instance.deleteAfter),
};
