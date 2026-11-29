import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/chat_sender.dart';
import 'package:petbridge/features/chat/application/chat_sync.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/application/conversation_entries.dart';
import 'package:petbridge/features/chat/presentation/chat_route_guard.dart';
import 'package:petbridge/features/chat/presentation/sender_name.dart';
import 'package:petbridge/features/chat/presentation/widgets/courier_card.dart';
import 'package:petbridge/features/chat/presentation/widgets/input_bar.dart';
import 'package:petbridge/features/chat/presentation/widgets/message_list.dart';
import 'package:petbridge/features/chat/presentation/widgets/own_bubble.dart';
import 'package:petbridge/features/chat/presentation/widgets/phrase_bar.dart';
import 'package:petbridge/features/chat/presentation/widgets/polish_toggle.dart';
import 'package:petbridge/features/chat/presentation/widgets/send_notices.dart';
import 'package:petbridge/features/room/application/room_live.dart';
import 'package:petbridge/features/room/application/room_view.dart';
import 'package:petbridge/features/room/presentation/room_member_name.dart';

/// Direct messages with [peerId] in [roomId] (spec 6.4): their messages
/// as courier cards on the left, the user's own as bubbles on the right.
/// Once the peer has left the room the history stays and the input is off.
class DmPage extends StatelessWidget {
  const new({required this.roomId, required this.peerId, super.key});

  final String roomId;
  final String peerId;

  @override
  Widget build(BuildContext context) => ChatRouteGuard(
    roomId: roomId,
    peerId: peerId,
    builder: (_, _, peer) =>
        _DmView(conversation: DmConversation(roomId, peerId), peer: peer),
  );
}

class _DmView extends ConsumerStatefulWidget {
  const new({required this.conversation, required this.peer});

  final DmConversation conversation;

  /// `null` while the peer is not in the room.
  final LiveMember? peer;

  @override
  ConsumerState<_DmView> createState() => _DmViewState();
}

class _DmViewState extends ConsumerState<_DmView> {
  /// The peer as last seen, so the name stays once they have left.
  LiveMember? _lastPeer;

  /// The list as last built: kept while names stay the same, so presence
  /// updates do not rebuild it.
  Widget? _list;
  (RoomNames, ChatSender?, ChatSync?, AppLocalizations)? _listFor;

  /// Whether the next text is polished. Off with each visit.
  bool _polish = false;

  String _peerName(AppLocalizations l, RoomNames names) {
    final peer = widget.peer ?? _lastPeer;
    if (peer != null) return memberDisplayName(l, peer);
    // Never seen here: the name their newest message came with.
    final entries =
        ref.watch(conversationEntriesProvider(widget.conversation)).value ??
        const [];
    for (final e in entries.reversed) {
      if (e case SentEntry(:final message) when !message.mine) {
        return senderName(l, message, names);
      }
    }
    return l.room_member_unknown;
  }

  Widget _messages(
    AppLocalizations l,
    RoomNames names,
    ChatSender? sender,
    ChatSync? sync,
  ) {
    final key = (names, sender, sync, l);
    final list = _list;
    if (list != null && _listFor == key) return list;
    _listFor = key;
    return _list = MessageList(
      conversation: widget.conversation,
      itemBuilder: (context, entry, {required deliver}) => switch (entry) {
        SentEntry(:final message) when !message.mine => CourierCard(
          message: message,
          name: senderName(l, message, names),
          deliver: deliver,
          onPolish: sync == null ? null : () => sync.polish(message),
        ),
        UnsentEntry(:final item) => OwnBubble(
          entry: entry,
          onRetry: () => sender?.retry(item.clientMsgId),
          onDiscard: () => sender?.discard(item.clientMsgId),
        ),
        SentEntry() => OwnBubble(entry: entry),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = widget.conversation;
    if (widget.peer case final peer?) _lastPeer = peer;
    final names = ref.watch(
      roomViewProvider(c.roomId)
          .select((v) => v == null ? RoomNames.empty : RoomNames(v.members)),
    );
    // Off only once the room is known and the peer is not in it: while the
    // room is not loaded the peer is not known to have left.
    final peerLeft = ref.watch(
      roomViewProvider(
        c.roomId,
      ).select((v) => v != null && !v.members.any((m) => m.userId == c.peerId)),
    );
    final name = _peerName(l, names);
    final sender = ref.watch(chatSenderProvider);
    final sync = ref.watch(chatSyncProvider);
    // Not through ref later: the bar may call it after the page is gone.
    final draft = ref.read(draftProvider(c).notifier);

    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: SendNotices(
        child: Column(
          children: [
            Expanded(child: _messages(l, names, sender, sync)),
            PhraseBar(conversation: c, enabled: !peerLeft),
            InputBar(
              hint: l.chat_dm_hint(name),
              enabled: !peerLeft,
              disabledReason: l.chat_peer_left,
              leading: PolishToggle(
                value: _polish,
                enabled: !peerLeft,
                onChanged: (v) => setState(() => _polish = v),
              ),
              initialText: ref.read(draftProvider(c)),
              onChanged: draft.set,
              onSend: (text) async {
                // Without a sender the text must come back.
                if (sender == null) throw const AppFailure(AppFailure.unknown);
                await sender.sendText(c, text, polish: _polish);
              },
            ),
          ],
        ),
      ),
    );
  }
}
