// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_me_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateMeResponse200 _$UpdateMeResponse200FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['data'],
    disallowNullValues: const ['data'],
  );
  return UpdateMeResponse200(
    data: Profile.fromJson(json['data'] as Map<String, dynamic>),
    additionalProperties:
        UpdateMeResponse200._extras(json, 'additionalProperties') == null
        ? const {}
        : UpdateMeResponse200._readExtras(
            UpdateMeResponse200._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UpdateMeResponse200ToJson(
  UpdateMeResponse200 instance,
) => <String, dynamic>{'data': instance.data.toJson()};
