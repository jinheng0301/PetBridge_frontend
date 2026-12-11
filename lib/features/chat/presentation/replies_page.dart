import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/chat_sender.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/application/conversation_entries.dart';
import 'package:petbridge/features/chat/presentation/chat_route_guard.dart';
import 'package:petbridge/features/chat/presentation/message_safety.dart';
import 'package:petbridge/features/chat/presentation/sender_name.dart';
import 'package:petbridge/features/chat/presentation/widgets/input_bar.dart';
import 'package:petbridge/features/chat/presentation/widgets/message_list.dart';
import 'package:petbridge/features/chat/presentation/widgets/notice_card.dart';
import 'package:petbridge/features/chat/presentation/widgets/send_notices.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/room_view.dart';
import 'package:petbridge/features/room/presentation/room_member_name.dart';

/// All replies to one notice, the notice on top (notice replies spec 5.7).
/// Replies are only translated, so there is no polish here.
class RepliesPage extends StatelessWidget {
  const new({required this.roomId, required this.noticeId, super.key});

  final String roomId;
  final String noticeId;

  @override
  Widget build(BuildContext context) => ChatRouteGuard(
    roomId: roomId,
    builder: (_, room, _) => _RepliesView(room: room, noticeId: noticeId),
  );
}

class _RepliesView extends ConsumerWidget {
  const new({required this.room, required this.noticeId});

  final Room room;
  final String noticeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final under = ReplyConversation(room.id, noticeId);
    final view = roomViewProvider(room.id);
    final names = ref.watch(
      view.select((v) => v == null ? RoomNames.empty : RoomNames(v.members)),
    );
    final memberCount =
        ref.watch(view.select((v) => v?.memberCount)) ?? room.memberCount;
    final me = ref.watch(
      sessionControllerProvider.select((s) => s is SessionReady ? s.me : null),
    );
    final myMember = me == null ? null : names[me.id];
    final myName = myMember != null
        ? memberDisplayName(l, myMember)
        : me?.nickname ?? '';
    final notice = ref.watch(
      conversationEntriesProvider(NoticeConversation(room.id)).select(
        (e) => [
          for (final x in e.value ?? const <ChatEntry>[])
            if (x case SentEntry(:final message) when message.id == noticeId)
              message,
        ].firstOrNull,
      ),
    );
    final sender = ref.watch(chatSenderProvider);
    String nameOf(ChatMessage m) => m.mine ? myName : senderName(l, m, names);

    return Scaffold(
      appBar: AppBar(title: Text(l.chat_replies_title)),
      body: SendNotices(
        child: Column(
          children: [
            if (notice != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: NoticeCard(
                  entry: SentEntry(notice),
                  name: nameOf(notice),
                  mine: notice.mine,
                ),
              ),
            Expanded(
              child: MessageList(
                conversation: under,
                itemBuilder: (context, entry, {required deliver}) =>
                    switch (entry) {
                      SentEntry(:final message) => NoticeCard(
                        entry: entry,
                        name: nameOf(message),
                        mine: message.mine,
                        // A reply can be reported on its own (spec 5.3).
                        onLongPress: message.mine
                            ? null
                            : () => openMessageSafety(
                                context,
                                ref,
                                roomId: room.id,
                                message: message,
                                name: nameOf(message),
                              ),
                      ),
                      UnsentEntry(:final item) => NoticeCard(
                        entry: entry,
                        name: myName,
                        mine: true,
                        petType: me?.petType,
                        onRetry: () => sender?.retry(item.clientMsgId),
                        onDiscard: () => sender?.discard(item.clientMsgId),
                      ),
                    },
              ),
            ),
            InputBar(
              hint: l.chat_reply_hint,
              enabled: memberCount > 1,
              disabledReason: l.chat_notice_alone,
              onSend: (text) async {
                if (sender == null) throw const AppFailure(AppFailure.unknown);
                await sender.sendText(under, text);
              },
            ),
          ],
        ),
      ),
    );
  }
}
