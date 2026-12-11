import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/safety/application/blocks.dart';
import 'package:petbridge/features/safety/presentation/person_sheet.dart';
import 'package:petbridge/features/safety/presentation/safety_actions.dart';

/// Report or block the sender of [message], called [name] on screen: the
/// long-press menu of notices and replies.
Future<void> openMessageSafety(
  BuildContext context,
  WidgetRef ref, {
  required String roomId,
  required ChatMessage message,
  required String name,
}) async {
  final action = await showPersonSheet(
    context,
    title: name,
    blocked: ref.read(isBlockedProvider(message.senderId)),
    forMessage: true,
  );
  if (action == null || !context.mounted) return;
  await runPersonAction(
    context,
    ref,
    action,
    roomId: roomId,
    userId: message.senderId,
    name: name,
    petType: message.senderPet,
    messageId: message.id,
  );
}
