// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inbox_unread_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InboxUnreadResponse200 _$InboxUnreadResponse200FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['data'],
    disallowNullValues: const ['data'],
  );
  return InboxUnreadResponse200(
    data: InboxUnreadResponse200Data.fromJson(
      json['data'] as Map<String, dynamic>,
    ),
    additionalProperties:
        InboxUnreadResponse200._extras(json, 'additionalProperties') == null
        ? const {}
        : InboxUnreadResponse200._readExtras(
            InboxUnreadResponse200._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$InboxUnreadResponse200ToJson(
  InboxUnreadResponse200 instance,
) => <String, dynamic>{'data': instance.data.toJson()};
