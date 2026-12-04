import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/presentation/widgets/notice_card.dart';
import 'package:petbridge/features/pet/presentation/pet_view.dart';

import '../../helpers/pump_app.dart';
import 'chat_fixtures.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    ChatEntry entry, {
    bool mineCard = false,
    VoidCallback? onRetry,
  }) => pumpLocalized(
    tester,
    Scaffold(
      body: NoticeCard(
        entry: entry,
        name: 'Yuki',
        mine: mineCard,
        onRetry: onRetry,
        onDiscard: () {},
      ),
    ),
  );

  testWidgets('theirs: name, campaign icon, switcher, full width', (
    tester,
  ) async {
    await show(
      tester,
      SentEntry(theirs(1, delivery: delivery(baseText: 'hello'))),
    );
    expect(find.text('Yuki'), findsOneWidget);
    expect(find.byIcon(Icons.campaign_outlined), findsOneWidget);
    expect(find.text('hello'), findsOneWidget);
    await tester.tap(find.text(en.chat_view_original_lang(en.lang_name_ja)));
    await tester.pumpAndSettle();
    expect(find.text('hi'), findsOneWidget);
    final screen =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;
    expect(tester.getSize(find.byType(NoticeCard)).width, screen);
  });

  testWidgets('mine shows the "me" label instead of the name', (tester) async {
    await show(tester, SentEntry(mine(1)), mineCard: true);
    expect(find.text(en.chat_me), findsOneWidget);
    expect(find.text('Yuki'), findsNothing);
    expect(find.text('hello'), findsOneWidget);
  });

  testWidgets('unsent shows the state line and retry', (tester) async {
    var retried = 0;
    final item = OutboxItem(
      clientMsgId: 'c',
      conversation: kNotice,
      kind: MessageKind.text,
      text: 'notice!',
      polish: false,
      createdAt: kT0,
      state: OutboxState.failed,
      attempts: 1,
      errorCode: 'NETWORK_ERROR',
    );
    await show(
      tester,
      UnsentEntry(item),
      mineCard: true,
      onRetry: () => retried++,
    );
    expect(find.text('notice!'), findsOneWidget);
    await tester.tap(find.text(en.chat_failed));
    expect(retried, 1);
  });

  testWidgets('semantics reads sender and text', (tester) async {
    final handle = tester.ensureSemantics();
    await show(tester, SentEntry(theirs(1)));
    expect(find.bySemanticsLabel('Yuki: hi'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('own unsent entry uses the petType fallback', (tester) async {
    final item = OutboxItem(
      clientMsgId: 'c',
      conversation: kNotice,
      kind: MessageKind.text,
      text: 'notice!',
      polish: false,
      createdAt: kT0,
      state: OutboxState.sending,
      attempts: 0,
    );
    await pumpLocalized(
      tester,
      Scaffold(
        body: NoticeCard(
          entry: UnsentEntry(item),
          name: 'Yuki',
          mine: true,
          petType: 'clever_fox',
        ),
      ),
    );
    expect(tester.widget<PetView>(find.byType(PetView)).petType, 'clever_fox');
  });

  testWidgets('long text at 320 wide in every locale', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final long = List.filled(500, 'あ').join();
    for (final locale in AppLocalizations.supportedLocales) {
      await pumpLocalized(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            child: NoticeCard(
              entry: SentEntry(
                theirs(
                  1,
                  delivery: delivery(
                    baseText: long.replaceAll('あ', 'a'),
                    polish: PolishStatus.done,
                    polishedText: 'p',
                  ),
                ),
              ),
              name: 'Yuki' * 10,
              mine: false,
            ),
          ),
        ),
        locale: locale,
      );
      expect(tester.takeException(), isNull, reason: '$locale');
    }
  });
  testWidgets('long press calls onLongPress', (tester) async {
    var pressed = 0;
    await pumpLocalized(
      tester,
      Scaffold(
        body: NoticeCard(
          entry: SentEntry(theirs(1, delivery: delivery(baseText: 'hi'))),
          name: 'Yuki',
          mine: false,
          onLongPress: () => pressed++,
        ),
      ),
    );
    await tester.longPress(find.byType(NoticeCard));
    expect(pressed, 1);
  });
}
