// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'widget_snapshot_me.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WidgetSnapshotMe _$WidgetSnapshotMeFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['pet_type']);
  return WidgetSnapshotMe(
    petType: json['pet_type'] as String?,
    additionalProperties:
        WidgetSnapshotMe._extras(json, 'additionalProperties') == null
        ? const {}
        : WidgetSnapshotMe._readExtras(
            WidgetSnapshotMe._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$WidgetSnapshotMeToJson(WidgetSnapshotMe instance) =>
    <String, dynamic>{'pet_type': instance.petType};
