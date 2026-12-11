// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inbox_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InboxItem _$InboxItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'kind',
      'room_id',
      'room_owner_nickname',
      'actor',
      'actor_count',
      'message_id',
      'notice_id',
      'excerpt',
      'created_at',
      'updated_at',
      'read',
    ],
    disallowNullValues: const [
      'id',
      'kind',
      'actor_count',
      'created_at',
      'updated_at',
      'read',
    ],
  );
  return InboxItem(
    id: json['id'] as String,
    kind: InboxItem._read_kind(json['kind']),
    roomId: json['room_id'] as String?,
    roomOwnerNickname: json['room_owner_nickname'] as String?,
    actor: json['actor'] == null
        ? null
        : SenderInfo.fromJson(json['actor'] as Map<String, dynamic>),
    actorCount: InboxItem._read_actorCount(json['actor_count']),
    messageId: json['message_id'] as String?,
    noticeId: json['notice_id'] as String?,
    excerpt: json['excerpt'] as String?,
    createdAt: InboxItem._read_createdAt(json['created_at']),
    updatedAt: InboxItem._read_updatedAt(json['updated_at']),
    read: json['read'] as bool,
    additionalProperties:
        InboxItem._extras(json, 'additionalProperties') == null
        ? const {}
        : InboxItem._readExtras(
            InboxItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$InboxItemToJson(InboxItem instance) => <String, dynamic>{
  'id': instance.id,
  'kind': ?InboxItem._write_kind(instance.kind),
  'room_id': instance.roomId,
  'room_owner_nickname': instance.roomOwnerNickname,
  'actor': instance.actor?.toJson(),
  'actor_count': ?InboxItem._write_actorCount(instance.actorCount),
  'message_id': instance.messageId,
  'notice_id': instance.noticeId,
  'excerpt': instance.excerpt,
  'created_at': ?InboxItem._write_createdAt(instance.createdAt),
  'updated_at': ?InboxItem._write_updatedAt(instance.updatedAt),
  'read': instance.read,
};
