// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'widget_room_latest_letter.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WidgetRoomLatestLetter _$WidgetRoomLatestLetterFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['from_nickname', 'scope', 'sent_at'],
    disallowNullValues: const ['scope', 'sent_at'],
  );
  return WidgetRoomLatestLetter(
    fromNickname: json['from_nickname'] as String?,
    scope: WidgetRoomLatestLetter._read_scope(json['scope']),
    sentAt: WidgetRoomLatestLetter._read_sentAt(json['sent_at']),
    additionalProperties:
        WidgetRoomLatestLetter._extras(json, 'additionalProperties') == null
        ? const {}
        : WidgetRoomLatestLetter._readExtras(
            WidgetRoomLatestLetter._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$WidgetRoomLatestLetterToJson(
  WidgetRoomLatestLetter instance,
) => <String, dynamic>{
  'from_nickname': instance.fromNickname,
  'scope': ?WidgetRoomLatestLetter._write_scope(instance.scope),
  'sent_at': ?WidgetRoomLatestLetter._write_sentAt(instance.sentAt),
};
