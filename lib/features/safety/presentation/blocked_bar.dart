import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';

/// Takes the place of the DM input while the peer is blocked: says why
/// nothing can be sent and offers to unblock.
class BlockedBar extends StatelessWidget {
  const new({required this.onUnblock, super.key});

  final VoidCallback onUnblock;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Container(
        key: const Key('blocked-bar'),
        width: double.infinity,
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.safety_blocked_bar,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            TextButton(
              key: const Key('blocked-bar-unblock'),
              onPressed: onUnblock,
              child: Text(l.safety_unblock),
            ),
          ],
        ),
      ),
    );
  }
}
