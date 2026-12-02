// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_checkins_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExportCheckinsItem _$ExportCheckinsItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['room_id', 'local_day', 'energy', 'created_at'],
    disallowNullValues: const ['room_id', 'local_day', 'energy', 'created_at'],
  );
  return ExportCheckinsItem(
    roomId: json['room_id'] as String,
    localDay: json['local_day'] as String,
    energy: ExportCheckinsItem._read_energy(json['energy']),
    createdAt: ExportCheckinsItem._read_createdAt(json['created_at']),
    additionalProperties:
        ExportCheckinsItem._extras(json, 'additionalProperties') == null
        ? const {}
        : ExportCheckinsItem._readExtras(
            ExportCheckinsItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ExportCheckinsItemToJson(ExportCheckinsItem instance) =>
    <String, dynamic>{
      'room_id': instance.roomId,
      'local_day': instance.localDay,
      'energy': ?ExportCheckinsItem._write_energy(instance.energy),
      'created_at': ?ExportCheckinsItem._write_createdAt(instance.createdAt),
    };
