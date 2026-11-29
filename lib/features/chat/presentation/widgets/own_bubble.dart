import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/presentation/widgets/message_body.dart';
import 'package:petbridge/features/chat/presentation/widgets/unsent_status.dart';

/// The user's own message in a private chat: on the right, the original
/// text, with the outbox state below while it has not been sent.
class OwnBubble extends StatelessWidget {
  const new({required this.entry, this.onRetry, this.onDiscard, super.key});

  final ChatEntry entry;
  final VoidCallback? onRetry;
  final VoidCallback? onDiscard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (text, item) = switch (entry) {
      SentEntry(:final message) => (message.text, null),
      UnsentEntry(:final item) => (item.text ?? '', item),
    };
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.8,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: MessageText(
                  name: AppLocalizations.of(context).chat_me,
                  text: text,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
            if (item != null)
              UnsentStatus(item: item, onRetry: onRetry, onDiscard: onDiscard),
          ],
        ),
      ),
    );
  }
}
