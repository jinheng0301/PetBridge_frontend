// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'widget_snapshot.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WidgetSnapshot _$WidgetSnapshotFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['generated_at', 'me', 'rooms'],
    disallowNullValues: const ['generated_at', 'me', 'rooms'],
  );
  return WidgetSnapshot(
    generatedAt: WidgetSnapshot._read_generatedAt(json['generated_at']),
    me: WidgetSnapshotMe.fromJson(json['me'] as Map<String, dynamic>),
    rooms: (json['rooms'] as List<dynamic>)
        .map((e) => WidgetRoom.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        WidgetSnapshot._extras(json, 'additionalProperties') == null
        ? const {}
        : WidgetSnapshot._readExtras(
            WidgetSnapshot._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$WidgetSnapshotToJson(WidgetSnapshot instance) =>
    <String, dynamic>{
      'generated_at': ?WidgetSnapshot._write_generatedAt(instance.generatedAt),
      'me': instance.me.toJson(),
      'rooms': instance.rooms.map((e) => e.toJson()).toList(),
    };
