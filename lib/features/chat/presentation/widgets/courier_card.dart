import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/presentation/widgets/deliver_in.dart';
import 'package:petbridge/features/chat/presentation/widgets/message_body.dart';
import 'package:petbridge/features/chat/presentation/widgets/polish_button.dart';
import 'package:petbridge/features/pet/presentation/pet_view.dart';

export 'package:petbridge/features/chat/presentation/widgets/message_body.dart'
    show CardView, availableViews, defaultView;

/// A message from the other person: their pet, name and time, and the text
/// with the translation and polish views (spec 6.5).
class CourierCard extends StatelessWidget {
  const new({
    required this.message,
    required this.name,
    this.deliver = false,
    this.onPolish,
    this.onLongPress,
    super.key,
  });

  final ChatMessage message;

  /// The sender's display name.
  final String name;

  /// Play the delivery animation (live arrivals only).
  final bool deliver;

  /// The "polish with AI" action; no button when null or when the message
  /// cannot be polished.
  final Future<void> Function()? onPolish;

  /// Report or block the sender.
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final card = DeliverIn(
      play: deliver,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.85,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  CardHeader(
                    petType: message.senderPet,
                    name: name,
                    time: message.createdAt,
                  ),
                  const SizedBox(height: 8),
                  MessageBody(message: message, name: name),
                  if (onPolish != null && canPolish(message))
                    PolishButton(onPolish: onPolish!),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final onLongPress = this.onLongPress;
    if (onLongPress == null) return card;
    return GestureDetector(onLongPress: onLongPress, child: card);
  }
}

/// Pet, name and time of a card. Purely visual: the body reads the name.
class CardHeader extends StatelessWidget {
  const new({
    required this.petType,
    required this.name,
    required this.time,
    this.leading,
    super.key,
  });

  final String? petType;
  final String name;
  final DateTime time;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ExcludeSemantics(
      child: Row(
        children: [
          if (leading case final leading?) ...[
            leading,
            const SizedBox(width: 6),
          ],
          PetView(petType: petType ?? '', size: 36),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            DateFormat.Hm().format(time.toLocal()),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
