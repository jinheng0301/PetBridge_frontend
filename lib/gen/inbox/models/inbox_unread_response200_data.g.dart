// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inbox_unread_response200_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InboxUnreadResponse200Data _$InboxUnreadResponse200DataFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['has_unread'],
    disallowNullValues: const ['has_unread'],
  );
  return InboxUnreadResponse200Data(
    hasUnread: json['has_unread'] as bool,
    additionalProperties:
        InboxUnreadResponse200Data._extras(json, 'additionalProperties') == null
        ? const {}
        : InboxUnreadResponse200Data._readExtras(
            InboxUnreadResponse200Data._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$InboxUnreadResponse200DataToJson(
  InboxUnreadResponse200Data instance,
) => <String, dynamic>{'has_unread': instance.hasUnread};
