// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'share_card.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ShareCard _$ShareCardFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'code',
      'status',
      'expires_at',
      'pet_type',
      'member_count',
      'capacity',
      'member_pets',
    ],
    disallowNullValues: const [
      'code',
      'status',
      'expires_at',
      'member_count',
      'capacity',
      'member_pets',
    ],
  );
  return ShareCard(
    code: json['code'] as String,
    status: ShareCard._read_status(json['status']),
    expiresAt: ShareCard._read_expiresAt(json['expires_at']),
    petType: json['pet_type'] as String?,
    memberCount: ShareCard._read_memberCount(json['member_count']),
    capacity: ShareCard._read_capacity(json['capacity']),
    memberPets: (json['member_pets'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    additionalProperties:
        ShareCard._extras(json, 'additionalProperties') == null
        ? const {}
        : ShareCard._readExtras(
            ShareCard._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ShareCardToJson(ShareCard instance) => <String, dynamic>{
  'code': instance.code,
  'status': ?ShareCard._write_status(instance.status),
  'expires_at': ?ShareCard._write_expiresAt(instance.expiresAt),
  'pet_type': instance.petType,
  'member_count': ?ShareCard._write_memberCount(instance.memberCount),
  'capacity': ?ShareCard._write_capacity(instance.capacity),
  'member_pets': instance.memberPets,
};
