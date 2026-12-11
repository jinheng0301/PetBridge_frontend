// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'list_replies_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ListRepliesResponse200 _$ListRepliesResponse200FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['data'],
    disallowNullValues: const ['data'],
  );
  return ListRepliesResponse200(
    data: MessagePage.fromJson(json['data'] as Map<String, dynamic>),
    additionalProperties:
        ListRepliesResponse200._extras(json, 'additionalProperties') == null
        ? const {}
        : ListRepliesResponse200._readExtras(
            ListRepliesResponse200._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ListRepliesResponse200ToJson(
  ListRepliesResponse200 instance,
) => <String, dynamic>{'data': instance.data.toJson()};
