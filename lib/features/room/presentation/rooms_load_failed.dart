import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/config/error_codes.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';

/// The first load of the room list failed and there is nothing to show:
/// the error and a retry. Shared by the room and chat tabs.
class RoomsLoadFailed extends ConsumerWidget {
  const new({required this.failure, super.key});

  final AppFailure failure;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(localizedError(l, failure), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () async {
                try {
                  await ref.read(roomsProvider.notifier).refresh();
                } on AppFailure {
                  // Still failing; the error stays on screen.
                }
              },
              child: Text(l.common_retry),
            ),
          ],
        ),
      ),
    );
  }
}
