// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_blocks_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExportBlocksItem _$ExportBlocksItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['created_at'],
    disallowNullValues: const ['created_at'],
  );
  return ExportBlocksItem(
    nickname: json['nickname'] as String?,
    createdAt: ExportBlocksItem._read_createdAt(json['created_at']),
    additionalProperties:
        ExportBlocksItem._extras(json, 'additionalProperties') == null
        ? const {}
        : ExportBlocksItem._readExtras(
            ExportBlocksItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ExportBlocksItemToJson(ExportBlocksItem instance) =>
    <String, dynamic>{
      'nickname': ?instance.nickname,
      'created_at': ?ExportBlocksItem._write_createdAt(instance.createdAt),
    };
