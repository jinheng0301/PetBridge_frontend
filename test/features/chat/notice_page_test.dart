import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/presentation/widgets/notice_card.dart';
import 'package:petbridge/features/chat/presentation/widgets/own_bubble.dart';

import '../../helpers/pump_app.dart';
import 'chat_fixtures.dart';
import 'chat_page_harness.dart';

void main() {
  late ChatPageHarness h;

  final members = [
    seat(kMe, 1, nickname: 'Aki'),
    seat(kPeer, 2, nickname: 'Yuki'),
  ];

  setUp(() {
    h = ChatPageHarness()
      ..setUp()
      ..listRooms([room(members)]);
  });
  tearDown(() => h.tearDown());

  Future<void> open(WidgetTester tester, {String ageBand = '18_plus'}) =>
      h.pump(tester, Routes.noticePath(kRoom), ageBand: ageBand);

  testWidgets('everything is a notice card, mine says "You"', (tester) async {
    h.of(kNotice).current = [
      SentEntry(theirs(1, conversation: kNotice, nickname: null)),
      SentEntry(mine(2, conversation: kNotice)),
      failed('c1', conversation: kNotice),
    ];
    await open(tester);

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text(en.chat_notice_title),
      ),
      findsOneWidget,
    );
    expect(find.text(en.chat_notice_hint), findsOneWidget);
    expect(find.byType(OwnBubble), findsNothing);
    final cards = tester.widgetList<NoticeCard>(find.byType(NoticeCard));
    expect(
      cards.map((c) => (c.mine, c.name)),
      unorderedEquals([(false, 'Yuki'), (true, 'Aki'), (true, 'Aki')]),
    );
    // My pet stands in on what has not been sent.
    expect(
      cards.firstWhere((c) => c.entry is UnsentEntry).petType,
      'happy_shiba',
    );
    expect(find.text(en.chat_me), findsNWidgets(2));
    verify(() => h.sync.openConversation(kNotice)).called(1);
  });

  testWidgets('posts to the room', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), 'meeting at 9');
    await tester.pump();
    await tester.tap(find.byTooltip(en.chat_send));
    await tester.pump();

    expect(h.sent, [(kNotice, 'meeting at 9')]);
  });

  testWidgets('alone in the room: no notices can be sent', (tester) async {
    h.listRooms([
      room([members.first]),
    ]);
    h.of(kNotice).current = [SentEntry(theirs(1, conversation: kNotice))];
    await open(tester);

    expect(find.text(en.chat_notice_alone), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(NoticeCard), findsOneWidget);
  });

  testWidgets('minors may read and post notices', (tester) async {
    await open(tester, ageBand: '13_17');
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('without a sender the notice comes back', (tester) async {
    await h.pump(tester, Routes.noticePath(kRoom), withSender: false);
    await tester.enterText(find.byType(TextField), 'meeting');
    await tester.pump();
    await tester.tap(find.byTooltip(en.chat_send));
    await tester.pumpAndSettle();

    expect(find.text('meeting'), findsOneWidget);
    expect(find.text(en.err_UNKNOWN), findsOneWidget);
  });
}
