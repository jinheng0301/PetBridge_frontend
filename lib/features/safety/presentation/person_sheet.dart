import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';

/// What the user picked in [showPersonSheet].
enum PersonAction { report, block, unblock }

/// The sheet for someone else's pet or message: report, and block (or
/// unblock when [blocked]). [forMessage] words the first row as reporting
/// that message. Completes with `null` when dismissed. Removing a member
/// is only on the manage page.
Future<PersonAction?> showPersonSheet(
  BuildContext context, {
  required String title,
  required bool blocked,
  bool forMessage = false,
}) {
  return showModalBottomSheet<PersonAction>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      final l = AppLocalizations.of(context);
      void pick(PersonAction a) => Navigator.of(context).pop(a);
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ListTile(
              key: const Key('person-sheet-report'),
              leading: const Icon(Icons.flag_outlined),
              title: Text(
                forMessage ? l.safety_report_message : l.safety_report,
              ),
              onTap: () => pick(PersonAction.report),
            ),
            if (blocked)
              ListTile(
                key: const Key('person-sheet-unblock'),
                leading: const Icon(Icons.lock_open),
                title: Text(l.safety_unblock),
                onTap: () => pick(PersonAction.unblock),
              )
            else
              ListTile(
                key: const Key('person-sheet-block'),
                leading: const Icon(Icons.block),
                title: Text(l.safety_block),
                onTap: () => pick(PersonAction.block),
              ),
          ],
        ),
      );
    },
  );
}
