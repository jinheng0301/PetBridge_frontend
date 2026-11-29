// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'block_list.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BlockList _$BlockListFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['items'],
    disallowNullValues: const ['items'],
  );
  return BlockList(
    items: (json['items'] as List<dynamic>)
        .map((e) => BlockedUser.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        BlockList._extras(json, 'additionalProperties') == null
        ? const {}
        : BlockList._readExtras(
            BlockList._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$BlockListToJson(BlockList instance) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
};
