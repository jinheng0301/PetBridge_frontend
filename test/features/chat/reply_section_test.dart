import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/chat_sender.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/application/replies.dart';
import 'package:petbridge/features/chat/presentation/widgets/polish_toggle.dart';

import '../../helpers/pump_app.dart';
import 'chat_fixtures.dart';
import 'chat_page_harness.dart';

void main() {
  late ChatPageHarness h;

  final members = [
    seat(kMe, 1, nickname: 'Aki'),
    seat(kPeer, 2, nickname: 'Yuki'),
  ];
  final notice = theirs(1, conversation: kNotice);
  final under = ReplyConversation(kRoom, notice.id);

  setUp(() {
    h = ChatPageHarness()
      ..setUp()
      ..listRooms([room(members)]);
    h.of(kNotice).current = [SentEntry(notice)];
  });
  tearDown(() => h.tearDown());

  Future<void> open(
    WidgetTester tester, {
    Map<String, ({int count, List<ChatMessage> latest})> summary = const {},
    String? location,
  }) => h.pump(
    tester,
    location ?? Routes.noticePath(kRoom),
    overrides: [
      replySummaryProvider.overrideWith((ref, roomId) => Stream.value(summary)),
    ],
  );

  testWidgets('shows the two latest replies and "view all N" past two', (
    tester,
  ) async {
    final r2 = theirs(2, conversation: under);
    final r3 = mine(3, conversation: under);
    await open(
      tester,
      summary: {
        notice.id: (count: 3, latest: [r2, r3]),
      },
    );
    expect(find.textContaining('Yuki'), findsWidgets);
    expect(find.text(en.chat_reply_view_all(3)), findsOneWidget);

    await tester.tap(find.text(en.chat_reply_view_all(3)));
    await tester.pumpAndSettle();
    expect(
      h.router.routerDelegate.currentConfiguration.last.matchedLocation,
      Routes.noticeRepliesPath(kRoom, notice.id),
    );
  });

  testWidgets('no "view all" with two or fewer', (tester) async {
    await open(
      tester,
      summary: {
        notice.id: (count: 1, latest: [theirs(2, conversation: under)]),
      },
    );
    expect(find.textContaining('View all'), findsNothing);
  });

  testWidgets('reply button expands the box and sends under the notice', (
    tester,
  ) async {
    await open(tester);
    expect(find.text(en.chat_reply_hint), findsNothing);
    await tester.tap(find.text(en.chat_reply_action));
    await tester.pumpAndSettle();
    expect(find.text(en.chat_reply_hint), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, en.chat_reply_hint),
      'count me in',
    );
    await tester.pump();
    // The reply box sits in the card, above the page's own bar.
    await tester.tap(find.byTooltip(en.chat_send).first);
    await tester.pump();
    expect(h.sent, [(under, 'count me in')]);
    expect(h.sentPolish, [false]);
  });

  testWidgets('replies page lists replies and sends without polish', (
    tester,
  ) async {
    h.of(under).current = [
      SentEntry(theirs(2, conversation: under)),
      SentEntry(mine(3, conversation: under)),
    ];
    await open(tester, location: Routes.noticeRepliesPath(kRoom, notice.id));
    expect(find.text(en.chat_replies_title), findsOneWidget);
    expect(find.byType(PolishToggle), findsNothing);

    await tester.enterText(find.byType(TextField).last, 'ok!');
    await tester.pump();
    await tester.tap(find.byTooltip(en.chat_send).last);
    await tester.pump();
    expect(h.sent, [(under, 'ok!')]);
    expect(h.sentPolish, [false]);
  });

  testWidgets('long press on their reply opens the report menu', (
    tester,
  ) async {
    final theirReply = theirs(2, conversation: under);
    h.of(under).current = [
      SentEntry(theirReply),
      SentEntry(mine(3, conversation: under)),
    ];
    await open(tester, location: Routes.noticeRepliesPath(kRoom, notice.id));

    await tester.longPress(find.text(en.chat_me).last);
    await tester.pumpAndSettle();
    expect(find.text(en.safety_report_message), findsNothing);

    await tester.longPress(find.text('Yuki').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.safety_report_message));
    await tester.pumpAndSettle();
    expect(
      find.text('REPORT target=$kPeer&room=$kRoom&message=${theirReply.id}'),
      findsOneWidget,
    );
  });

  testWidgets('long press on a reply line under a notice opens the menu', (
    tester,
  ) async {
    final theirReply = theirs(2, conversation: under);
    await open(
      tester,
      summary: {
        notice.id: (count: 1, latest: [theirReply]),
      },
    );
    await tester.longPress(find.byKey(ValueKey('reply-line-${theirReply.id}')));
    await tester.pumpAndSettle();
    expect(find.text(en.safety_report_message), findsOneWidget);
  });

  testWidgets('a reply over the daily limit shows the reply_daily toast', (
    tester,
  ) async {
    await open(tester);
    h.notices.add(SendNotice.replyDaily);
    await tester.pump();
    await tester.pump();
    expect(find.text(en.chat_reply_daily), findsOneWidget);
  });
}
