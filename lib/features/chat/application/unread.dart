import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart'
    show ProviderFamily, StreamProviderFamily;
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/application/conversation_list.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';
import 'package:petbridge/features/room/application/room_view.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';

/// The most a badge counts exactly; beyond it shows "99+".
const kMaxUnreadShown = 99;

/// The count as a badge shows it, `99+` when it is more than
/// [kMaxUnreadShown].
String unreadLabel(int count) =>
    count > kMaxUnreadShown ? '$kMaxUnreadShown+' : '$count';

/// Unread messages by [Conversation.key] for a room, from the store. Empty
/// without a store.
final StreamProviderFamily<Map<String, int>, String> _unreadByKeyProvider =
    StreamProvider.family(
      (ref, roomId) =>
          ref.watch(chatStoreProvider)?.watchUnread(roomId) ??
          const Stream<Map<String, int>>.empty(),
    );

/// Unread messages of one conversation.
final ProviderFamily<int, Conversation> unreadProvider = Provider.family(
  (ref, c) => ref.watch(
    _unreadByKeyProvider(c.roomId).select((v) => v.value?[c.key] ?? 0),
  ),
);

/// Unread messages in the conversations of a room that are listed: its
/// notices and, for adults, the DMs with its current members.
final ProviderFamily<int, String> unreadInRoomProvider = Provider.family((
  ref,
  roomId,
) {
  final byKey = ref.watch(_unreadByKeyProvider(roomId)).value ?? const {};
  var total = byKey[NoticeConversation.noticeKey] ?? 0;
  if (ref.watch(dmAllowedProvider)) {
    final meId = ref.watch(readyUserIdProvider);
    final members = ref.watch(roomViewProvider(roomId))?.members ?? const [];
    for (final m in members) {
      if (m.userId != meId) total += byKey[m.userId] ?? 0;
    }
  }
  return total;
});

/// Unread messages over all the rooms the user is in.
final Provider<int> unreadTotalProvider = Provider((ref) {
  final rooms = ref.watch(roomsProvider).value ?? const [];
  return [for (final r in rooms) ref.watch(unreadInRoomProvider(r.id))]
      .fold(0, (a, b) => a + b);
});

/// Whether a room other than `roomId` has unread messages.
final ProviderFamily<bool, String> otherRoomUnreadProvider = Provider.family((
  ref,
  roomId,
) {
  final rooms = ref.watch(roomsProvider).value ?? const [];
  return rooms.any(
    (r) => r.id != roomId && ref.watch(unreadInRoomProvider(r.id)) > 0,
  );
});
