// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'list_inbox_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ListInboxResponse200 _$ListInboxResponse200FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['data'],
    disallowNullValues: const ['data'],
  );
  return ListInboxResponse200(
    data: InboxPage.fromJson(json['data'] as Map<String, dynamic>),
    additionalProperties:
        ListInboxResponse200._extras(json, 'additionalProperties') == null
        ? const {}
        : ListInboxResponse200._readExtras(
            ListInboxResponse200._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ListInboxResponse200ToJson(
  ListInboxResponse200 instance,
) => <String, dynamic>{'data': instance.data.toJson()};
