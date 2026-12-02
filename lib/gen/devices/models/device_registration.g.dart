// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_registration.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeviceRegistration _$DeviceRegistrationFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['install_id', 'platform'],
    disallowNullValues: const ['install_id', 'platform', 'widget_installed'],
  );
  return DeviceRegistration(
    installId: json['install_id'] as String,
    platform: DeviceRegistration._read_platform(json['platform']),
    pushToken: json['push_token'] as String?,
    locale: json['locale'] as String?,
    widgetInstalled:
        DeviceRegistration._presentValue(json, 'widget_installed') == null
        ? false
        : DeviceRegistration._read_widgetInstalled(
            DeviceRegistration._presentValue(json, 'widget_installed')
                as Object,
          ),
    additionalProperties:
        DeviceRegistration._extras(json, 'additionalProperties') == null
        ? const {}
        : DeviceRegistration._readExtras(
            DeviceRegistration._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$DeviceRegistrationToJson(DeviceRegistration instance) =>
    <String, dynamic>{
      'install_id': instance.installId,
      'platform': ?DeviceRegistration._write_platform(instance.platform),
      'push_token': ?instance.pushToken,
      'locale': ?instance.locale,
      'widget_installed': ?DeviceRegistration._write_widgetInstalled(
        instance.widgetInstalled,
      ),
    };
