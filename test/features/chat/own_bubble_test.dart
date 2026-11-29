import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/presentation/widgets/own_bubble.dart';

import '../../helpers/pump_app.dart';
import 'chat_fixtures.dart';

OutboxItem item(
  OutboxState state, {
  String? code,
  String? reason,
  String text = 'hello there',
}) => OutboxItem(
  clientMsgId: 'c1',
  conversation: kDm,
  kind: MessageKind.text,
  text: text,
  polish: false,
  createdAt: kT0,
  state: state,
  attempts: 1,
  errorCode: code,
  errorReason: reason,
);

void main() {
  var retries = 0;
  var discards = 0;
  Future<void> show(WidgetTester tester, ChatEntry entry) {
    retries = 0;
    discards = 0;
    return pumpLocalized(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: OwnBubble(
            entry: entry,
            onRetry: () => retries++,
            onDiscard: () => discards++,
          ),
        ),
      ),
    );
  }

  testWidgets('sent shows text only', (tester) async {
    await show(tester, SentEntry(mine(1)));
    expect(find.text('hello'), findsOneWidget);
    expect(find.byType(TextButton), findsNothing);
  });

  testWidgets('queued and sending', (tester) async {
    await show(tester, UnsentEntry(item(OutboxState.queued)));
    expect(find.text(en.chat_queued), findsOneWidget);
    await show(tester, UnsentEntry(item(OutboxState.sending)));
    expect(find.text(en.chat_sending), findsOneWidget);
    expect(find.text('hello there'), findsOneWidget);
  });

  testWidgets('failed: tap retries, delete discards', (tester) async {
    await show(
      tester,
      UnsentEntry(item(OutboxState.failed, code: 'NETWORK_ERROR')),
    );
    await tester.tap(find.text(en.chat_failed));
    expect(retries, 1);
    await tester.tap(find.text(en.chat_delete_unsent));
    expect(discards, 1);
  });

  testWidgets('blocked: no retry, can delete', (tester) async {
    await show(
      tester,
      UnsentEntry(item(OutboxState.blocked, code: 'CONTENT_BLOCKED')),
    );
    expect(find.text(en.chat_undelivered), findsOneWidget);
    await tester.tap(find.text(en.chat_undelivered));
    expect(retries, 0);
    await tester.tap(find.text(en.chat_delete_unsent));
    expect(discards, 1);
  });

  testWidgets('final failures show their reason, no retry', (tester) async {
    final cases = {
      'AGE_RESTRICTED': en.chat_dm_restricted,
      'VALIDATION_FAILED': en.chat_peer_left,
      'ROOM_NOT_FOUND': en.err_ROOM_NOT_FOUND,
    };
    for (final MapEntry(:key, :value) in cases.entries) {
      await show(tester, UnsentEntry(item(OutboxState.failed, code: key)));
      expect(find.text(value), findsOneWidget, reason: key);
      await tester.tap(find.text(value));
      expect(retries, 0);
      expect(find.text(en.chat_delete_unsent), findsOneWidget);
    }
  });

  testWidgets('notice_daily text, still retryable', (tester) async {
    await show(
      tester,
      UnsentEntry(
        item(OutboxState.failed, code: 'RATE_LIMITED', reason: 'notice_daily'),
      ),
    );
    await tester.tap(find.text(en.chat_notice_daily));
    expect(retries, 1);
  });

  testWidgets('semantics reads "me: text"', (tester) async {
    final handle = tester.ensureSemantics();
    await show(tester, SentEntry(mine(1)));
    expect(find.bySemanticsLabel('${en.chat_me}: hello'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('long text does not overflow in any locale', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final locale in AppLocalizations.supportedLocales) {
      for (final state in [OutboxState.failed, OutboxState.blocked]) {
        await pumpLocalized(
          tester,
          Scaffold(
            body: SingleChildScrollView(
              child: OwnBubble(
                entry: UnsentEntry(
                  item(
                    state,
                    code: 'NETWORK_ERROR',
                    text: List.filled(500, 'あ').join(),
                  ),
                ),
                onRetry: () {},
                onDiscard: () {},
              ),
            ),
          ),
          locale: locale,
        );
        expect(tester.takeException(), isNull, reason: '$locale $state');
      }
    }
  });
}
