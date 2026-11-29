// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'blocked_user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BlockedUser _$BlockedUserFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['user_id', 'nickname', 'pet_type', 'blocked_at'],
    disallowNullValues: const ['user_id', 'blocked_at'],
  );
  return BlockedUser(
    userId: json['user_id'] as String,
    nickname: json['nickname'] as String?,
    petType: json['pet_type'] as String?,
    blockedAt: BlockedUser._read_blockedAt(json['blocked_at']),
    additionalProperties:
        BlockedUser._extras(json, 'additionalProperties') == null
        ? const {}
        : BlockedUser._readExtras(
            BlockedUser._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$BlockedUserToJson(BlockedUser instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'nickname': instance.nickname,
      'pet_type': instance.petType,
      'blocked_at': ?BlockedUser._write_blockedAt(instance.blockedAt),
    };
