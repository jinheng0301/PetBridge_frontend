// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'decor_list_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DecorListItem _$DecorListItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['item_id', 'threshold', 'unlocked_at'],
    disallowNullValues: const ['item_id', 'threshold'],
  );
  return DecorListItem(
    itemId: json['item_id'] as String,
    threshold: DecorListItem._read_threshold(json['threshold']),
    unlockedAt: DecorListItem._read_unlockedAt(json['unlocked_at']),
    additionalProperties:
        DecorListItem._extras(json, 'additionalProperties') == null
        ? const {}
        : DecorListItem._readExtras(
            DecorListItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$DecorListItemToJson(DecorListItem instance) =>
    <String, dynamic>{
      'item_id': instance.itemId,
      'threshold': ?DecorListItem._write_threshold(instance.threshold),
      'unlocked_at': DecorListItem._write_unlockedAt(instance.unlockedAt),
    };
