import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart'
    show ProviderFamily, StreamProviderFamily;
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';
import 'package:petbridge/features/room/application/room_live.dart';
import 'package:petbridge/features/room/application/room_view.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';

/// Whether the user may use direct messages: adults only.
final dmAllowedProvider = Provider<bool>(
  (ref) => ref.watch(
    sessionControllerProvider.select(
      (s) => s is SessionReady && s.me.ageBand == '18_plus',
    ),
  ),
);

/// The newest message of each conversation of a room, by
/// [Conversation.key]. Empty without a store.
final StreamProviderFamily<Map<String, ChatMessage>, String>
lastMessagesProvider = StreamProvider.family(
  (ref, roomId) =>
      ref.watch(chatStoreProvider)?.watchLast(roomId) ??
      const Stream<Map<String, ChatMessage>>.empty(),
);

/// One line of the conversation list. [member] is `null` on the notice row.
class ConversationRow {
  const new({required this.conversation, this.member, this.last});

  final Conversation conversation;
  final LiveMember? member;

  /// The newest message, if any.
  final ChatMessage? last;
}

/// The conversations of a room in display order: the room notices first,
/// then the other members that have messages (newest first), then the rest
/// by seat. Minors only get the notices.
final ProviderFamily<List<ConversationRow>, String> conversationListProvider =
    Provider.family(_conversationList);

List<ConversationRow> _conversationList(Ref ref, String roomId) {
  final last = ref.watch(lastMessagesProvider(roomId)).value ?? const {};
  final notice = ConversationRow(
    conversation: NoticeConversation(roomId),
    last: last[NoticeConversation.noticeKey],
  );
  if (!ref.watch(dmAllowedProvider)) return [notice];

  final meId = ref.watch(readyUserIdProvider);
  final members = ref.watch(roomViewProvider(roomId))?.members ?? const [];
  final rows = [
    for (final m in members)
      if (m.userId != meId)
        ConversationRow(
          conversation: DmConversation(roomId, m.userId),
          member: m,
          last: last[m.userId],
        ),
  ];
  // Ids are UUIDv7: the larger is the newer. The sort is stable, so
  // members without messages keep their seat order.
  final talked = [
    for (final r in rows)
      if (r.last != null) r,
  ]..sort((a, b) => b.last!.id.compareTo(a.last!.id));
  return [
    notice,
    ...talked,
    for (final r in rows)
      if (r.last == null) r,
  ];
}

/// What a conversation row shows of [m]: the user's own words as written;
/// another's translation (polished if that is done), or their original
/// while the translation is not done.
String previewText(ChatMessage m) {
  if (m.mine) return m.text;
  final d = m.delivery;
  if (d == null || d.translation != TranslationStatus.done) return m.text;
  if (d.polish == PolishStatus.done && d.polishedText != null) {
    return d.polishedText!;
  }
  return d.baseText ?? m.text;
}
