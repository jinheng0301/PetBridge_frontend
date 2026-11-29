// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'block_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BlockRequest _$BlockRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['user_id'],
    disallowNullValues: const ['user_id'],
  );
  return BlockRequest(
    userId: json['user_id'] as String,
    additionalProperties:
        BlockRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : BlockRequest._readExtras(
            BlockRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$BlockRequestToJson(BlockRequest instance) =>
    <String, dynamic>{'user_id': instance.userId};
