// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checkin_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CheckinResponse200 _$CheckinResponse200FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['data'],
    disallowNullValues: const ['data'],
  );
  return CheckinResponse200(
    data: CheckinResult.fromJson(json['data'] as Map<String, dynamic>),
    additionalProperties:
        CheckinResponse200._extras(json, 'additionalProperties') == null
        ? const {}
        : CheckinResponse200._readExtras(
            CheckinResponse200._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CheckinResponse200ToJson(CheckinResponse200 instance) =>
    <String, dynamic>{'data': instance.data.toJson()};
