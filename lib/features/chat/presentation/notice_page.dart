import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/chat_sender.dart';
import 'package:petbridge/features/chat/application/chat_sync.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/application/conversation_entries.dart';
import 'package:petbridge/features/chat/presentation/chat_route_guard.dart';
import 'package:petbridge/features/chat/presentation/message_safety.dart';
import 'package:petbridge/features/chat/presentation/sender_name.dart';
import 'package:petbridge/features/chat/presentation/widgets/deliver_in.dart';
import 'package:petbridge/features/chat/presentation/widgets/input_bar.dart';
import 'package:petbridge/features/chat/presentation/widgets/message_list.dart';
import 'package:petbridge/features/chat/presentation/widgets/notice_card.dart';
import 'package:petbridge/features/chat/presentation/widgets/phrase_bar.dart';
import 'package:petbridge/features/chat/presentation/widgets/polish_toggle.dart';
import 'package:petbridge/features/chat/presentation/widgets/reaction_bar.dart';
import 'package:petbridge/features/chat/presentation/widgets/reply_section.dart';
import 'package:petbridge/features/chat/presentation/widgets/send_notices.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/room_view.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';
import 'package:petbridge/features/room/presentation/room_member_name.dart';

/// The room's notice board (spec 6.4): everyone's notices as full-width
/// cards, the user's own marked "me". Nothing can be posted while the user
/// is alone in the room.
class NoticePage extends StatelessWidget {
  const new({required this.roomId, super.key});

  final String roomId;

  @override
  Widget build(BuildContext context) => ChatRouteGuard(
    roomId: roomId,
    builder: (_, room, _) => _NoticeView(room: room),
  );
}

class _NoticeView extends ConsumerStatefulWidget {
  const new({required this.room});

  final Room room;

  @override
  ConsumerState<_NoticeView> createState() => _NoticeViewState();
}

class _NoticeViewState extends ConsumerState<_NoticeView> {
  /// Report or block the sender of [message].
  Future<void> _safety(
    BuildContext context,
    ChatMessage message,
    String name,
  ) => openMessageSafety(
    context,
    ref,
    roomId: widget.room.id,
    message: message,
    name: name,
  );

  /// The list as last built: kept while names stay the same, so presence
  /// updates do not rebuild it.
  Widget? _list;
  (RoomNames, ChatSender?, ChatSync?, AppLocalizations, String, String?, bool)?
  _listFor;

  /// Whether the next text is polished. Off with each visit.
  bool _polish = false;

  Widget _messages(
    AppLocalizations l,
    RoomNames names,
    ChatSender? sender,
    ChatSync? sync,
    String myName,
    String? myPet,
    bool canReply,
  ) {
    final key = (names, sender, sync, l, myName, myPet, canReply);
    final list = _list;
    if (list != null && _listFor == key) return list;
    _listFor = key;
    return _list = MessageList(
      conversation: NoticeConversation(widget.room.id),
      itemBuilder: (context, entry, {required deliver}) {
        final card = switch (entry) {
          SentEntry(:final message) => NoticeCard(
            entry: entry,
            name: message.mine ? myName : senderName(l, message, names),
            mine: message.mine,
            petType: message.mine ? myPet : null,
            onPolish: sync == null ? null : () => sync.polish(message),
            onLongPress: message.mine
                ? null
                : () =>
                      _safety(context, message, senderName(l, message, names)),
            footer: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                ReactionBar(roomId: widget.room.id, messageId: message.id),
                ReplySection(
                  notice: message,
                  enabled: canReply,
                  nameOf: (r) => r.mine ? myName : senderName(l, r, names),
                ),
              ],
            ),
          ),
          UnsentEntry(:final item) => NoticeCard(
            entry: entry,
            name: myName,
            mine: true,
            petType: myPet,
            onRetry: () => sender?.retry(item.clientMsgId),
            onDiscard: () => sender?.discard(item.clientMsgId),
          ),
        };
        final theirs = entry is SentEntry && !entry.message.mine;
        return DeliverIn(play: deliver && theirs, child: card);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final room = widget.room;
    final c = NoticeConversation(room.id);
    final view = roomViewProvider(room.id);
    final names = ref.watch(
      view.select((v) => v == null ? RoomNames.empty : RoomNames(v.members)),
    );
    final memberCount =
        ref.watch(view.select((v) => v?.memberCount)) ?? room.memberCount;
    final meId = ref.watch(readyUserIdProvider);
    final me = ref.watch(
      sessionControllerProvider.select((s) => s is SessionReady ? s.me : null),
    );
    final myMember = meId == null ? null : names[meId];
    final myName = myMember != null
        ? memberDisplayName(l, myMember)
        : me?.nickname ?? '';
    final myPet = me?.petType ?? myMember?.petType;
    final sender = ref.watch(chatSenderProvider);
    final sync = ref.watch(chatSyncProvider);
    // Not through ref later: the bar may call it after the page is gone.
    final draft = ref.read(draftProvider(c).notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l.chat_notice_title)),
      body: SendNotices(
        child: Column(
          children: [
            Expanded(
              child: _messages(
                l,
                names,
                sender,
                sync,
                myName,
                myPet,
                memberCount > 1,
              ),
            ),
            PhraseBar(conversation: c, enabled: memberCount > 1),
            InputBar(
              hint: l.chat_notice_hint,
              enabled: memberCount > 1,
              disabledReason: l.chat_notice_alone,
              leading: PolishToggle(
                value: _polish,
                enabled: memberCount > 1,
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
