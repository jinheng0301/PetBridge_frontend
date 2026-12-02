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
import 'package:petbridge/features/room/presentation/leaving_tag.dart';
import 'package:petbridge/features/room/presentation/room_member_name.dart';
import 'package:petbridge/features/safety/application/blocks.dart';
import 'package:petbridge/features/safety/presentation/blocked_bar.dart';
import 'package:petbridge/features/safety/presentation/person_sheet.dart';
import 'package:petbridge/features/safety/presentation/safety_actions.dart';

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
  @override
  void initState() {
    super.initState();
    // A block list that failed to load is tried again when a DM opens.
    ref.read(blocksProvider.notifier).reloadIfFailed();
  }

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
          onLongPress: () => _safety(
            context,
            senderName(l, message, names),
            messageId: message.id,
          ),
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

  /// Report or block the peer, about [messageId] when set.
  Future<void> _safety(
    BuildContext context,
    String name, {
    String? messageId,
  }) async {
    final c = widget.conversation;
    final action = await showPersonSheet(
      context,
      title: name,
      blocked: ref.read(isBlockedProvider(c.peerId)),
      forMessage: messageId != null,
    );
    if (action == null || !context.mounted) return;
    await _run(context, action, name, messageId: messageId);
  }

  Future<void> _run(
    BuildContext context,
    PersonAction action,
    String name, {
    String? messageId,
  }) {
    final c = widget.conversation;
    return runPersonAction(
      context,
      ref,
      action,
      roomId: c.roomId,
      userId: c.peerId,
      name: name,
      petType: (widget.peer ?? _lastPeer)?.petType,
      messageId: messageId,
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
    final blocked = ref.watch(isBlockedProvider(c.peerId));
    final sender = ref.watch(chatSenderProvider);
    final sync = ref.watch(chatSyncProvider);
    // Not through ref later: the bar may call it after the page is gone.
    final draft = ref.read(draftProvider(c).notifier);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Flexible(
              child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            if ((widget.peer ?? _lastPeer)?.leavingAt != null)
              const LeavingTag(),
          ],
        ),
        actions: [
          PopupMenuButton<PersonAction>(
            key: const Key('dm-menu'),
            onSelected: (a) => _run(context, a, name),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: PersonAction.report,
                child: Text(l.safety_report),
              ),
              if (ref.read(isBlockedProvider(c.peerId)))
                PopupMenuItem(
                  value: PersonAction.unblock,
                  child: Text(l.safety_unblock),
                )
              else
                PopupMenuItem(
                  value: PersonAction.block,
                  child: Text(l.safety_block),
                ),
            ],
          ),
        ],
      ),
      body: SendNotices(
        child: Column(
          children: [
            Expanded(child: _messages(l, names, sender, sync)),
            if (blocked)
              BlockedBar(
                onUnblock: () => _run(context, PersonAction.unblock, name),
              )
            else ...[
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
                  if (sender == null) {
                    throw const AppFailure(AppFailure.unknown);
                  }
                  await sender.sendText(c, text, polish: _polish);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
