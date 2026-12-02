import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/config/error_codes.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/room/presentation/member_sheet.dart';

/// Asks, then deletes the account (3-day grace period). On success the
/// session ends and the router leaves this page.
Future<void> confirmAndDeleteAccount(
  BuildContext context,
  WidgetRef ref,
) async {
  final l = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l.account_delete_title),
      content: Text(l.account_delete_body),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l.account_think_again),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(foregroundColor: roomDanger),
          child: Text(l.account_delete_confirm),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  // Covers the page until the server answers, so nothing is tapped twice.
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const PopScope(
      canPop: false,
      child: Center(
        child: CircularProgressIndicator(key: Key('delete-progress')),
      ),
    ),
  );
  try {
    await ref.read(sessionControllerProvider.notifier).deleteAccount();
  } on AppFailure catch (f) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          f.status == 429 ? l.account_too_often : localizedError(l, f),
        ),
      ),
    );
  } finally {
    if (navigator.mounted && navigator.canPop()) navigator.pop();
  }
}
