import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/presentation/widgets/courier_card.dart';
import 'package:petbridge/features/chat/presentation/widgets/message_body.dart';
import 'package:petbridge/features/chat/presentation/widgets/polish_button.dart';
import 'package:petbridge/features/chat/presentation/widgets/unsent_status.dart';

/// One notice on the room's notice board: full width, everybody's (spec 6.4).
class NoticeCard extends StatelessWidget {
  const new({
    required this.entry,
    required this.name,
    required this.mine,
    this.petType,
    this.onRetry,
    this.onDiscard,
    this.onPolish,
    this.onLongPress,
    this.footer,
    super.key,
  });

  final ChatEntry entry;
  final String name;

  /// Shows "me" instead of [name].
  final bool mine;

  /// The pet to show when the entry has none of its own.
  final String? petType;
  final VoidCallback? onRetry;
  final VoidCallback? onDiscard;

  /// The "polish with AI" action; no button when null or when the message
  /// cannot be polished.
  final Future<void> Function()? onPolish;

  /// Report or block the sender.
  final VoidCallback? onLongPress;

  /// Under a sent notice: its reactions and replies.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shown = mine ? l.chat_me : name;
    final (pet, time) = switch (entry) {
      SentEntry(:final message) => (
        message.senderPet ?? petType,
        message.createdAt,
      ),
      UnsentEntry(:final item) => (petType, item.createdAt),
    };
    final card = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          CardHeader(
            petType: pet,
            name: shown,
            time: time,
            leading: Icon(Icons.campaign_outlined, color: scheme.primary),
          ),
          const SizedBox(height: 8),
          switch (entry) {
            SentEntry(:final message) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                MessageBody(message: message, name: shown),
                if (onPolish != null && canPolish(message))
                  PolishButton(onPolish: onPolish!),
                ?footer,
              ],
            ),
            UnsentEntry(:final item) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MessageText(name: shown, text: item.text ?? ''),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: UnsentStatus(
                    item: item,
                    onRetry: onRetry,
                    onDiscard: onDiscard,
                  ),
                ),
              ],
            ),
          },
        ],
      ),
    );
    final onLongPress = this.onLongPress;
    if (onLongPress == null) return card;
    return GestureDetector(onLongPress: onLongPress, child: card);
  }
}
