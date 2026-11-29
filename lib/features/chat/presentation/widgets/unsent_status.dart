import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/chat_sender.dart';

/// The state line of a message that has not reached the server, with retry
/// and delete (spec 6.8). Shared by the own bubble and the notice card.
class UnsentStatus extends StatelessWidget {
  const new({required this.item, this.onRetry, this.onDiscard, super.key});

  final OutboxItem item;
  final VoidCallback? onRetry;
  final VoidCallback? onDiscard;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final quiet = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final error = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.error,
    );
    final delete = onDiscard == null
        ? null
        : TextButton(onPressed: onDiscard, child: Text(l.chat_delete_unsent));
    switch (item.state) {
      case OutboxState.queued:
        return Text(l.chat_queued, style: quiet);
      case OutboxState.sending:
        return Text(l.chat_sending, style: quiet);
      case OutboxState.blocked:
        return _row(Text(l.chat_undelivered, style: error), delete);
      case OutboxState.failed:
        final text = _reason(l, item);
        if (!canRetry(item)) return _row(Text(text, style: error), delete);
        return _row(
          Semantics(
            button: true,
            label: text,
            excludeSemantics: true,
            onTap: onRetry,
            child: InkWell(
              onTap: onRetry,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  widthFactor: 1,
                  child: Text(text, style: error),
                ),
              ),
            ),
          ),
          delete,
        );
    }
  }

  Widget _row(Widget text, Widget? delete) => Wrap(
    alignment: WrapAlignment.end,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 8,
    children: [text, ?delete],
  );
}

String _reason(AppLocalizations l, OutboxItem item) => switch (item.errorCode) {
  'AGE_RESTRICTED' => l.chat_dm_restricted,
  'VALIDATION_FAILED' => l.chat_peer_left,
  'ROOM_NOT_FOUND' => l.err_ROOM_NOT_FOUND,
  'RATE_LIMITED' when item.errorReason == 'notice_daily' => l.chat_notice_daily,
  _ => l.chat_failed,
};
