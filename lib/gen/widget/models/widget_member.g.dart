// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'widget_member.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WidgetMember _$WidgetMemberFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['user_id', 'nickname', 'pet_type', 'presence'],
    disallowNullValues: const ['user_id', 'presence'],
  );
  return WidgetMember(
    userId: json['user_id'] as String,
    nickname: json['nickname'] as String?,
    petType: json['pet_type'] as String?,
    presence: WidgetMember._read_presence(json['presence']),
    additionalProperties:
        WidgetMember._extras(json, 'additionalProperties') == null
        ? const {}
        : WidgetMember._readExtras(
            WidgetMember._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$WidgetMemberToJson(WidgetMember instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'nickname': instance.nickname,
      'pet_type': instance.petType,
      'presence': ?WidgetMember._write_presence(instance.presence),
    };
