// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'list_blocks_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ListBlocksResponse200 _$ListBlocksResponse200FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['data'],
    disallowNullValues: const ['data'],
  );
  return ListBlocksResponse200(
    data: BlockList.fromJson(json['data'] as Map<String, dynamic>),
    additionalProperties:
        ListBlocksResponse200._extras(json, 'additionalProperties') == null
        ? const {}
        : ListBlocksResponse200._readExtras(
            ListBlocksResponse200._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ListBlocksResponse200ToJson(
  ListBlocksResponse200 instance,
) => <String, dynamic>{'data': instance.data.toJson()};
