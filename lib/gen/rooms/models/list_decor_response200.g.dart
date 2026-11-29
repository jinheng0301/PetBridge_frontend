// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'list_decor_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ListDecorResponse200 _$ListDecorResponse200FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['data'],
    disallowNullValues: const ['data'],
  );
  return ListDecorResponse200(
    data: DecorList.fromJson(json['data'] as Map<String, dynamic>),
    additionalProperties:
        ListDecorResponse200._extras(json, 'additionalProperties') == null
        ? const {}
        : ListDecorResponse200._readExtras(
            ListDecorResponse200._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ListDecorResponse200ToJson(
  ListDecorResponse200 instance,
) => <String, dynamic>{'data': instance.data.toJson()};
