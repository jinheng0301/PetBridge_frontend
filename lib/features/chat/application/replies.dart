import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show StreamProviderFamily;
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';

/// What a notice card shows of its replies: how many there are here and the
/// newest two, oldest first.
typedef ReplySummary = ({int count, List<ChatMessage> latest});

/// Per notice id of a room, its [ReplySummary]. Empty without a store.
final StreamProviderFamily<Map<String, ReplySummary>, String>
replySummaryProvider = StreamProvider.autoDispose.family(
  (ref, roomId) =>
      ref.watch(chatStoreProvider)?.watchReplySummary(roomId) ??
      Stream.value(const <String, ReplySummary>{}),
);
