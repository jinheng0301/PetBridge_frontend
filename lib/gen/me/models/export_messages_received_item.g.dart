// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_messages_received_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExportMessagesReceivedItem _$ExportMessagesReceivedItemFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'created_at',
      'room_id',
      'scope',
      'sender_deleted',
      'kind',
      'src_lang',
      'body',
      'target_lang',
    ],
    disallowNullValues: const [
      'id',
      'created_at',
      'room_id',
      'scope',
      'sender_deleted',
      'kind',
      'src_lang',
      'body',
      'target_lang',
    ],
  );
  return ExportMessagesReceivedItem(
    id: json['id'] as String,
    createdAt: ExportMessagesReceivedItem._read_createdAt(json['created_at']),
    roomId: json['room_id'] as String,
    scope: ExportMessagesReceivedItem._read_scope(json['scope']),
    senderNickname: json['sender_nickname'] as String?,
    senderDeleted: json['sender_deleted'] as bool,
    kind: ExportMessagesReceivedItem._read_kind(json['kind']),
    phraseId: json['phrase_id'] as String?,
    srcLang: json['src_lang'] as String,
    body: json['body'] as String,
    targetLang: json['target_lang'] as String,
    translation: json['translation'] as String?,
    polished: json['polished'] as String?,
    additionalProperties:
        ExportMessagesReceivedItem._extras(json, 'additionalProperties') == null
        ? const {}
        : ExportMessagesReceivedItem._readExtras(
            ExportMessagesReceivedItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ExportMessagesReceivedItemToJson(
  ExportMessagesReceivedItem instance,
) => <String, dynamic>{
  'id': instance.id,
  'created_at': ?ExportMessagesReceivedItem._write_createdAt(
    instance.createdAt,
  ),
  'room_id': instance.roomId,
  'scope': ?ExportMessagesReceivedItem._write_scope(instance.scope),
  'sender_nickname': ?instance.senderNickname,
  'sender_deleted': instance.senderDeleted,
  'kind': ?ExportMessagesReceivedItem._write_kind(instance.kind),
  'phrase_id': ?instance.phraseId,
  'src_lang': instance.srcLang,
  'body': instance.body,
  'target_lang': instance.targetLang,
  'translation': ?instance.translation,
  'polished': ?instance.polished,
};
