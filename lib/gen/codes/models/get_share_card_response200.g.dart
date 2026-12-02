// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_share_card_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetShareCardResponse200 _$GetShareCardResponse200FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['data'],
    disallowNullValues: const ['data'],
  );
  return GetShareCardResponse200(
    data: ShareCard.fromJson(json['data'] as Map<String, dynamic>),
    additionalProperties:
        GetShareCardResponse200._extras(json, 'additionalProperties') == null
        ? const {}
        : GetShareCardResponse200._readExtras(
            GetShareCardResponse200._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$GetShareCardResponse200ToJson(
  GetShareCardResponse200 instance,
) => <String, dynamic>{'data': instance.data.toJson()};
