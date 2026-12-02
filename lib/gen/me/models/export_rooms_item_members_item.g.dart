// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_rooms_item_members_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExportRoomsItemMembersItem _$ExportRoomsItemMembersItemFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['role'],
    disallowNullValues: const ['role'],
  );
  return ExportRoomsItemMembersItem(
    nickname: json['nickname'] as String?,
    petType: json['pet_type'] as String?,
    role: json['role'] as String,
    additionalProperties:
        ExportRoomsItemMembersItem._extras(json, 'additionalProperties') == null
        ? const {}
        : ExportRoomsItemMembersItem._readExtras(
            ExportRoomsItemMembersItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ExportRoomsItemMembersItemToJson(
  ExportRoomsItemMembersItem instance,
) => <String, dynamic>{
  'nickname': ?instance.nickname,
  'pet_type': ?instance.petType,
  'role': instance.role,
};
