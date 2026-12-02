import 'package:flutter/foundation.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/room/application/room_live.dart';
import 'package:petbridge/features/room/presentation/room_member_name.dart';

/// The members of a room as far as names go: equal when nobody's id,
/// nickname or pet changed, so presence updates do not rebuild a page that
/// selects it.
@immutable
class RoomNames {
  new(List<LiveMember> members)
    : _members = {for (final m in members) m.userId: m};

  static final empty = RoomNames(const []);

  final Map<String, LiveMember> _members;

  LiveMember? operator [](String userId) => _members[userId];

  @override
  bool operator ==(Object other) =>
      other is RoomNames &&
      other._members.length == _members.length &&
      _members.values.every((m) {
        final o = other._members[m.userId];
        return o != null && o.nickname == m.nickname && o.petType == m.petType;
      });

  @override
  int get hashCode => Object.hashAllUnordered([
    for (final m in _members.values)
      Object.hash(m.userId, m.nickname, m.petType),
  ]);
}

/// What the sender of [m] is called on a card: the member's current display
/// name while they are in the room, else the nickname the message came
/// with, else "Deleted user" (an erased account has no nickname; TRD 11.7).
String senderName(AppLocalizations l, ChatMessage m, RoomNames names) {
  final member = names[m.senderId];
  if (member != null) return memberDisplayName(l, member);
  final nickname = m.senderNickname;
  if (nickname != null && nickname.isNotEmpty) return nickname;
  return l.chat_sender_deleted;
}
