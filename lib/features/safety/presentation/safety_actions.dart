import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/config/error_codes.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/room/presentation/member_sheet.dart';
import 'package:petbridge/features/safety/application/blocks.dart';
import 'package:petbridge/features/safety/presentation/person_sheet.dart';

/// Carries out [action] picked for [userId] in [roomId]: opens the report
/// page, or blocks (after asking) or unblocks, with a snack bar either way.
Future<void> runPersonAction(
  BuildContext context,
  WidgetRef ref,
  PersonAction action, {
  required String roomId,
  required String userId,
  required String name,
  String? petType,
  String? messageId,
}) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final blocks = ref.read(blocksProvider.notifier);
  switch (action) {
    case PersonAction.report:
      await context.push(
        Routes.reportPath(target: userId, room: roomId, message: messageId),
      );
    case PersonAction.block:
      final ok = await confirmAction(
        context,
        title: l.safety_block_confirm_title(name),
        body: l.safety_block_confirm_body,
        confirmLabel: l.safety_block,
      );
      if (!ok) return;
      try {
        await blocks.block(userId, nickname: name, petType: petType);
        messenger.showSnackBar(SnackBar(content: Text(l.safety_blocked_toast)));
      } on AppFailure catch (f) {
        messenger.showSnackBar(SnackBar(content: Text(localizedError(l, f))));
      }
    case PersonAction.unblock:
      try {
        await blocks.unblock(userId);
        messenger.showSnackBar(
          SnackBar(content: Text(l.safety_unblocked_toast)),
        );
      } on AppFailure catch (f) {
        messenger.showSnackBar(SnackBar(content: Text(localizedError(l, f))));
      }
  }
}
