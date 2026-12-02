// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_past_memberships_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExportPastMembershipsItem _$ExportPastMembershipsItemFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['room_id', 'joined_at', 'left_at', 'left_reason'],
    disallowNullValues: const [
      'room_id',
      'joined_at',
      'left_at',
      'left_reason',
    ],
  );
  return ExportPastMembershipsItem(
    roomId: json['room_id'] as String,
    joinedAt: ExportPastMembershipsItem._read_joinedAt(json['joined_at']),
    leftAt: ExportPastMembershipsItem._read_leftAt(json['left_at']),
    leftReason: json['left_reason'] as String,
    additionalProperties:
        ExportPastMembershipsItem._extras(json, 'additionalProperties') == null
        ? const {}
        : ExportPastMembershipsItem._readExtras(
            ExportPastMembershipsItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ExportPastMembershipsItemToJson(
  ExportPastMembershipsItem instance,
) => <String, dynamic>{
  'room_id': instance.roomId,
  'joined_at': ?ExportPastMembershipsItem._write_joinedAt(instance.joinedAt),
  'left_at': ?ExportPastMembershipsItem._write_leftAt(instance.leftAt),
  'left_reason': instance.leftReason,
};
