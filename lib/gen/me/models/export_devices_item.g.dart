// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_devices_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExportDevicesItem _$ExportDevicesItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['platform', 'widget_installed'],
    disallowNullValues: const ['platform', 'widget_installed'],
  );
  return ExportDevicesItem(
    platform: json['platform'] as String,
    locale: json['locale'] as String?,
    widgetInstalled: json['widget_installed'] as bool,
    lastSeenAt: ExportDevicesItem._read_lastSeenAt(json['last_seen_at']),
    additionalProperties:
        ExportDevicesItem._extras(json, 'additionalProperties') == null
        ? const {}
        : ExportDevicesItem._readExtras(
            ExportDevicesItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ExportDevicesItemToJson(ExportDevicesItem instance) =>
    <String, dynamic>{
      'platform': instance.platform,
      'locale': ?instance.locale,
      'widget_installed': instance.widgetInstalled,
      'last_seen_at': ?ExportDevicesItem._write_lastSeenAt(instance.lastSeenAt),
    };
