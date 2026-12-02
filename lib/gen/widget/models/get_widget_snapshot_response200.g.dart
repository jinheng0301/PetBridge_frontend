// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_widget_snapshot_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetWidgetSnapshotResponse200 _$GetWidgetSnapshotResponse200FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['data'],
    disallowNullValues: const ['data'],
  );
  return GetWidgetSnapshotResponse200(
    data: WidgetSnapshot.fromJson(json['data'] as Map<String, dynamic>),
    additionalProperties:
        GetWidgetSnapshotResponse200._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : GetWidgetSnapshotResponse200._readExtras(
            GetWidgetSnapshotResponse200._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$GetWidgetSnapshotResponse200ToJson(
  GetWidgetSnapshotResponse200 instance,
) => <String, dynamic>{'data': instance.data.toJson()};
