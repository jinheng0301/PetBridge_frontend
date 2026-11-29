import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart'
    show NotifierProviderFamily, StreamProviderFamily;
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';

/// The lines of a conversation as stored: sent messages by id, then the
/// outbox by creation time. Empty without a store.
final StreamProviderFamily<List<ChatEntry>, Conversation>
conversationEntriesProvider = StreamProvider.autoDispose.family(
  (ref, c) =>
      ref.watch(chatStoreProvider)?.watch(c) ??
      Stream.value(const <ChatEntry>[]),
);

/// What the user has typed and not sent in a conversation. Only in memory:
/// it survives leaving the page, not the app or the session.
final NotifierProviderFamily<Draft, String, Conversation> draftProvider =
    NotifierProvider.family(Draft.new);

class Draft extends Notifier<String> {
  new(this.conversation);

  final Conversation conversation;

  @override
  String build() {
    // Another user starts without drafts, and a room the user is no longer
    // in takes its drafts with it.
    ref
      ..watch(readyUserIdProvider)
      ..watch(
        roomsProvider.select(
          (rooms) =>
              rooms.hasValue &&
              !rooms.requireValue.any((r) => r.id == conversation.roomId),
        ),
      );
    return '';
  }

  /// Also called by a page that is gone by then.
  void set(String text) {
    if (ref.mounted) state = text;
  }
}
