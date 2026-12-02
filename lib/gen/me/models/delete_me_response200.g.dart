// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delete_me_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeleteMeResponse200 _$DeleteMeResponse200FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['data'],
    disallowNullValues: const ['data'],
  );
  return DeleteMeResponse200(
    data: DeletionState.fromJson(json['data'] as Map<String, dynamic>),
    additionalProperties:
        DeleteMeResponse200._extras(json, 'additionalProperties') == null
        ? const {}
        : DeleteMeResponse200._readExtras(
            DeleteMeResponse200._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$DeleteMeResponse200ToJson(
  DeleteMeResponse200 instance,
) => <String, dynamic>{'data': instance.data.toJson()};
