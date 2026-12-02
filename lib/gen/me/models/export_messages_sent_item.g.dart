// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'export_messages_sent_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExportMessagesSentItem _$ExportMessagesSentItemFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'created_at',
      'room_id',
      'scope',
      'kind',
      'src_lang',
      'body',
      'polish_requested',
      'removed',
    ],
    disallowNullValues: const [
      'id',
      'created_at',
      'room_id',
      'scope',
      'kind',
      'src_lang',
      'body',
      'polish_requested',
      'removed',
    ],
  );
  return ExportMessagesSentItem(
    id: json['id'] as String,
    createdAt: ExportMessagesSentItem._read_createdAt(json['created_at']),
    roomId: json['room_id'] as String,
    scope: ExportMessagesSentItem._read_scope(json['scope']),
    toNickname: json['to_nickname'] as String?,
    kind: ExportMessagesSentItem._read_kind(json['kind']),
    phraseId: json['phrase_id'] as String?,
    srcLang: json['src_lang'] as String,
    body: json['body'] as String,
    polishRequested: json['polish_requested'] as bool,
    removed: json['removed'] as bool,
    additionalProperties:
        ExportMessagesSentItem._extras(json, 'additionalProperties') == null
        ? const {}
        : ExportMessagesSentItem._readExtras(
            ExportMessagesSentItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ExportMessagesSentItemToJson(
  ExportMessagesSentItem instance,
) => <String, dynamic>{
  'id': instance.id,
  'created_at': ?ExportMessagesSentItem._write_createdAt(instance.createdAt),
  'room_id': instance.roomId,
  'scope': ?ExportMessagesSentItem._write_scope(instance.scope),
  'to_nickname': ?instance.toNickname,
  'kind': ?ExportMessagesSentItem._write_kind(instance.kind),
  'phrase_id': ?instance.phraseId,
  'src_lang': instance.srcLang,
  'body': instance.body,
  'polish_requested': instance.polishRequested,
  'removed': instance.removed,
};
