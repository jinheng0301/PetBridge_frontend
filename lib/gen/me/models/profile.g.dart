// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Profile _$ProfileFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'onboarded', 'account_state', 'delete_after'],
    disallowNullValues: const ['id', 'onboarded', 'account_state'],
  );
  return Profile(
    id: json['id'] as String,
    nickname: json['nickname'] as String?,
    nativeLang: Profile._read_nativeLang(json['native_lang']),
    mbti: json['mbti'] as String?,
    petType: json['pet_type'] as String?,
    ageBand: Profile._read_ageBand(json['age_band']),
    tz: json['tz'] as String?,
    onboarded: json['onboarded'] as bool,
    accountState: Profile._read_accountState(json['account_state']),
    deleteAfter: Profile._read_deleteAfter(json['delete_after']),
    nativeLangNextChangeAt: Profile._read_nativeLangNextChangeAt(
      json['native_lang_next_change_at'],
    ),
    additionalProperties: Profile._extras(json, 'additionalProperties') == null
        ? const {}
        : Profile._readExtras(Profile._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$ProfileToJson(Profile instance) => <String, dynamic>{
  'id': instance.id,
  'nickname': ?instance.nickname,
  'native_lang': ?Profile._write_nativeLang(instance.nativeLang),
  'mbti': ?instance.mbti,
  'pet_type': ?instance.petType,
  'age_band': ?Profile._write_ageBand(instance.ageBand),
  'tz': ?instance.tz,
  'onboarded': instance.onboarded,
  'account_state': ?Profile._write_accountState(instance.accountState),
  'delete_after': Profile._write_deleteAfter(instance.deleteAfter),
  'native_lang_next_change_at': ?Profile._write_nativeLangNextChangeAt(
    instance.nativeLangNextChangeAt,
  ),
};
