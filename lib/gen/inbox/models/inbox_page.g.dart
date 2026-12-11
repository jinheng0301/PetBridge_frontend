// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inbox_page.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InboxPage _$InboxPageFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['items', 'has_more'],
    disallowNullValues: const ['items', 'has_more'],
  );
  return InboxPage(
    items: (json['items'] as List<dynamic>)
        .map((e) => InboxItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    hasMore: json['has_more'] as bool,
    additionalProperties:
        InboxPage._extras(json, 'additionalProperties') == null
        ? const {}
        : InboxPage._readExtras(
            InboxPage._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$InboxPageToJson(InboxPage instance) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'has_more': instance.hasMore,
};
