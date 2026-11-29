// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'decor_list.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DecorList _$DecorListFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['energy_total', 'next_threshold', 'items'],
    disallowNullValues: const ['energy_total', 'items'],
  );
  return DecorList(
    energyTotal: DecorList._read_energyTotal(json['energy_total']),
    nextThreshold: DecorList._read_nextThreshold(json['next_threshold']),
    items: (json['items'] as List<dynamic>)
        .map((e) => DecorListItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        DecorList._extras(json, 'additionalProperties') == null
        ? const {}
        : DecorList._readExtras(
            DecorList._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$DecorListToJson(DecorList instance) => <String, dynamic>{
  'energy_total': ?DecorList._write_energyTotal(instance.energyTotal),
  'next_threshold': DecorList._write_nextThreshold(instance.nextThreshold),
  'items': instance.items.map((e) => e.toJson()).toList(),
};
