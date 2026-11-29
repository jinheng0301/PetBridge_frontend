import 'package:flutter/foundation.dart';

/// Where a message belongs. A conversation is part of one room: the same
/// peer in two rooms is two conversations.
@immutable
sealed class Conversation {
  const new(this.roomId);

  /// The conversation of [roomId] stored under [key].
  factory of(String roomId, String key) => key == NoticeConversation.noticeKey
      ? NoticeConversation(roomId)
      : DmConversation(roomId, key);

  final String roomId;

  /// Identifies the conversation within its room.
  String get key;
}

/// The room's notice board: everyone in the room sees it.
final class NoticeConversation extends Conversation {
  const new(super.roomId);

  static const noticeKey = 'room';

  @override
  String get key => noticeKey;

  @override
  bool operator ==(Object other) =>
      other is NoticeConversation && other.roomId == roomId;

  @override
  int get hashCode => Object.hash(NoticeConversation, roomId);
}

/// Direct messages with [peerId], seen by the two of them only.
final class DmConversation extends Conversation {
  const new(super.roomId, this.peerId);

  final String peerId;

  @override
  String get key => peerId;

  @override
  bool operator ==(Object other) =>
      other is DmConversation &&
      other.roomId == roomId &&
      other.peerId == peerId;

  @override
  int get hashCode => Object.hash(DmConversation, roomId, peerId);
}
