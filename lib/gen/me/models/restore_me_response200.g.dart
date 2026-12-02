// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'restore_me_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RestoreMeResponse200 _$RestoreMeResponse200FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['data'],
    disallowNullValues: const ['data'],
  );
  return RestoreMeResponse200(
    data: Profile.fromJson(json['data'] as Map<String, dynamic>),
    additionalProperties:
        RestoreMeResponse200._extras(json, 'additionalProperties') == null
        ? const {}
        : RestoreMeResponse200._readExtras(
            RestoreMeResponse200._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RestoreMeResponse200ToJson(
  RestoreMeResponse200 instance,
) => <String, dynamic>{'data': instance.data.toJson()};
