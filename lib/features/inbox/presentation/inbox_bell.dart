import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/inbox/application/inbox.dart';

/// The bell at the top right of the chat tab: a dot while anything in the
/// inbox is unread (notice replies spec 5.7).
class InboxBell extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final unread = ref.watch(inboxUnreadProvider);
    return IconButton(
      tooltip: l.inbox_title,
      onPressed: () => unawaited(context.push(Routes.inbox)),
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.notifications_none_outlined),
          if (unread)
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                key: const ValueKey('inbox-bell-dot'),
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.error,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
