// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_rooms_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExportRoomsItem _$ExportRoomsItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'room_id',
      'is_owner',
      'joined_at',
      'energy',
      'decor',
      'members',
    ],
    disallowNullValues: const [
      'room_id',
      'is_owner',
      'joined_at',
      'energy',
      'decor',
      'members',
    ],
  );
  return ExportRoomsItem(
    roomId: json['room_id'] as String,
    isOwner: json['is_owner'] as bool,
    joinedAt: ExportRoomsItem._read_joinedAt(json['joined_at']),
    energy: ExportRoomsItem._read_energy(json['energy']),
    decor: (json['decor'] as List<dynamic>).map((e) => e as String).toList(),
    members: (json['members'] as List<dynamic>)
        .map(
          (e) => ExportRoomsItemMembersItem.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
    additionalProperties:
        ExportRoomsItem._extras(json, 'additionalProperties') == null
        ? const {}
        : ExportRoomsItem._readExtras(
            ExportRoomsItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ExportRoomsItemToJson(ExportRoomsItem instance) =>
    <String, dynamic>{
      'room_id': instance.roomId,
      'is_owner': instance.isOwner,
      'joined_at': ?ExportRoomsItem._write_joinedAt(instance.joinedAt),
      'energy': ?ExportRoomsItem._write_energy(instance.energy),
      'decor': instance.decor,
      'members': instance.members.map((e) => e.toJson()).toList(),
    };
