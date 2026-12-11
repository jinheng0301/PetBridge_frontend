import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/chat_sender.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/application/replies.dart';
import 'package:petbridge/features/chat/presentation/message_safety.dart';
import 'package:petbridge/features/chat/presentation/widgets/input_bar.dart';

/// Under a notice: its newest two replies, a link to all of them past two,
/// and a reply box that opens on demand (notice replies spec 5.7).
class ReplySection extends ConsumerStatefulWidget {
  const new({
    required this.notice,
    required this.nameOf,
    required this.enabled,
    super.key,
  });

  final ChatMessage notice;

  /// The name to show for a reply.
  final String Function(ChatMessage reply) nameOf;

  /// Whether replies can be sent (not alone in the room).
  final bool enabled;

  @override
  ConsumerState<ReplySection> createState() => _ReplySectionState();
}

class _ReplySectionState extends ConsumerState<ReplySection> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final notice = widget.notice;
    final roomId = notice.conversation.roomId;
    final summary = ref.watch(
      replySummaryProvider(roomId).select((s) => s.value?[notice.id]),
    );
    final under = ReplyConversation(roomId, notice.id);
    final sender = ref.watch(chatSenderProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (summary != null && summary.count > 0) ...[
          const Divider(height: 16),
          for (final r in summary.latest)
            GestureDetector(
              key: ValueKey('reply-line-${r.id}'),
              onLongPress: r.mine
                  ? null
                  : () => openMessageSafety(
                      context,
                      ref,
                      roomId: roomId,
                      message: r,
                      name: widget.nameOf(r),
                    ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${widget.nameOf(r)}  ',
                        style: theme.textTheme.labelMedium,
                      ),
                      TextSpan(text: replyText(r)),
                    ],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          if (summary.count > 2)
            TextButton(
              onPressed: () =>
                  context.push(Routes.noticeRepliesPath(roomId, notice.id)),
              child: Text(l.chat_reply_view_all(summary.count)),
            ),
        ],
        if (!_open)
          TextButton.icon(
            onPressed: widget.enabled
                ? () => setState(() => _open = true)
                : null,
            icon: const Icon(Icons.reply_outlined, size: 18),
            label: Text(l.chat_reply_action),
          )
        else
          InputBar(
            hint: l.chat_reply_hint,
            enabled: widget.enabled,
            onSend: (text) async {
              if (sender == null) throw const AppFailure(AppFailure.unknown);
              await sender.sendText(under, text);
            },
          ),
      ],
    );
  }
}

/// What a reply reads as in a short line: the user's translation when there
/// is one, else the original.
String replyText(ChatMessage m) => m.delivery?.baseText ?? m.text;
