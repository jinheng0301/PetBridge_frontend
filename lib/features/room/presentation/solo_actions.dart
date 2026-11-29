import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';

/// The two buttons offered while the user is alone: enter a friend's code,
/// or invite friends from the backpack. Shared by the room and chat tabs.
class SoloActions extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: FilledButton.tonal(
            onPressed: () => context.push(Routes.join),
            child: Text(
              l.room_join_button,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FilledButton(
            onPressed: () => context.go(Routes.homeBag),
            child: Text(
              l.room_invite,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }
}
