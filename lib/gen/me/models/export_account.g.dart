// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_account.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExportAccount _$ExportAccountFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['user_id', 'status', 'created_at', 'login_providers'],
    disallowNullValues: const [
      'user_id',
      'status',
      'created_at',
      'login_providers',
    ],
  );
  return ExportAccount(
    userId: json['user_id'] as String,
    nickname: json['nickname'] as String?,
    nativeLang: json['native_lang'] as String?,
    mbti: json['mbti'] as String?,
    petType: json['pet_type'] as String?,
    ageBand: json['age_band'] as String?,
    tz: json['tz'] as String?,
    region: json['region'] as String?,
    status: json['status'] as String,
    createdAt: ExportAccount._read_createdAt(json['created_at']),
    onboardedAt: ExportAccount._read_onboardedAt(json['onboarded_at']),
    deleteAfter: ExportAccount._read_deleteAfter(json['delete_after']),
    loginProviders: (json['login_providers'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    additionalProperties:
        ExportAccount._extras(json, 'additionalProperties') == null
        ? const {}
        : ExportAccount._readExtras(
            ExportAccount._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ExportAccountToJson(ExportAccount instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'nickname': ?instance.nickname,
      'native_lang': ?instance.nativeLang,
      'mbti': ?instance.mbti,
      'pet_type': ?instance.petType,
      'age_band': ?instance.ageBand,
      'tz': ?instance.tz,
      'region': ?instance.region,
      'status': instance.status,
      'created_at': ?ExportAccount._write_createdAt(instance.createdAt),
      'onboarded_at': ?ExportAccount._write_onboardedAt(instance.onboardedAt),
      'delete_after': ?ExportAccount._write_deleteAfter(instance.deleteAfter),
      'login_providers': instance.loginProviders,
    };
