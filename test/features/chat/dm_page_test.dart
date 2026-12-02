import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/chat_sender.dart';
import 'package:petbridge/features/chat/presentation/widgets/courier_card.dart';
import 'package:petbridge/features/chat/presentation/widgets/input_bar.dart';
import 'package:petbridge/features/chat/presentation/widgets/message_list.dart';
import 'package:petbridge/features/chat/presentation/widgets/own_bubble.dart';
import 'package:petbridge/features/chat/presentation/widgets/phrase_bar.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/room_live.dart';
import 'package:petbridge/features/room/application/room_view.dart';
import 'package:petbridge/features/safety/data/safety_repository.dart';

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

  Future<void> open(WidgetTester tester) =>
      h.pump(tester, Routes.dmPath(kRoom, kPeer));

  Finder title(String text) =>
      find.descendant(of: find.byType(AppBar), matching: find.text(text));

  testWidgets('the title is the peer, the hint names them', (tester) async {
    await open(tester);

    expect(title('Yuki'), findsOneWidget);
    expect(find.text(en.chat_dm_hint('Yuki')), findsOneWidget);
    verify(() => h.sync.openConversation(kDm)).called(1);
  });

  testWidgets('a peer without a nickname is called by their pet', (
    tester,
  ) async {
    h.listRooms([
      room([seat(kMe, 1), seat(kPeer, 2, petType: 'thinker_owl')]),
    ]);
    await open(tester);
    expect(title(en.pet_thinker_owl_name), findsOneWidget);
  });

  testWidgets('theirs are courier cards, mine are bubbles', (tester) async {
    h.of(kDm).current = [
      SentEntry(theirs(1, nickname: null)),
      SentEntry(mine(2)),
      failed('c1'),
    ];
    await open(tester);

    expect(find.byType(CourierCard), findsOneWidget);
    expect(tester.widget<CourierCard>(find.byType(CourierCard)).name, 'Yuki');
    expect(
      tester.widget<CourierCard>(find.byType(CourierCard)).deliver,
      isFalse,
    );
    expect(find.byType(OwnBubble), findsNWidgets(2));
  });

  testWidgets('retry and delete go to the sender', (tester) async {
    h.of(kDm).current = [failed('c1')];
    await open(tester);

    await tester.tap(find.text(en.chat_failed));
    await tester.pump();
    verify(() => h.sender.retry('c1')).called(1);

    await tester.tap(find.text(en.chat_delete_unsent));
    await tester.pump();
    verify(() => h.sender.discard('c1')).called(1);
  });

  testWidgets('sends to the peer', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), ' hello ');
    await tester.pump();
    await tester.tap(find.byTooltip(en.chat_send));
    await tester.pump();

    expect(h.sent, [(kDm, 'hello')]);
  });

  testWidgets('peer leaving shows chat_peer_left and disables input', (
    tester,
  ) async {
    h.of(kDm).current = [SentEntry(theirs(1))];
    await open(tester);
    h
        .container(tester)
        .read(roomLiveProvider(kRoom).notifier)
        .set(live([members.first]));
    await tester.pumpAndSettle();

    expect(find.text(en.chat_peer_left), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    // History stays, and so does the name.
    expect(find.byType(CourierCard), findsOneWidget);
    expect(title('Yuki'), findsOneWidget);
  });

  testWidgets('a room view that is not known keeps the input on', (
    tester,
  ) async {
    await h.pump(
      tester,
      Routes.dmPath(kRoom, kPeer),
      overrides: [roomViewProvider.overrideWith((ref, id) => null)],
    );

    expect(find.text(en.chat_peer_left), findsNothing);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('peer coming back enables it', (tester) async {
    await open(tester);
    final rooms = h.container(tester).read(roomLiveProvider(kRoom).notifier)
      ..set(live([members.first]));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);

    rooms.set(live(members));
    await tester.pumpAndSettle();
    expect(find.text(en.chat_peer_left), findsNothing);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('draft survives leaving the page', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), 'half a thought');
    await tester.pump();

    h.router.go(Routes.homeChat);
    await tester.pumpAndSettle();
    expect(find.text('LIST'), findsOneWidget);
    h.router.go(Routes.dmPath(kRoom, kPeer));
    await tester.pumpAndSettle();
    expect(find.text('half a thought'), findsOneWidget);

    await tester.tap(find.byTooltip(en.chat_send));
    await tester.pump();
    h.router.go(Routes.homeChat);
    await tester.pumpAndSettle();
    h.router.go(Routes.dmPath(kRoom, kPeer));
    await tester.pumpAndSettle();
    expect(find.text('half a thought'), findsNothing);
  });

  group('send notices', () {
    for (final (notice, text) in [
      (SendNotice.polishUsedUp, en.chat_polish_used_up),
      (SendNotice.rateLimited, en.chat_rate_limited),
      (SendNotice.noticeDaily, en.chat_notice_daily),
    ]) {
      testWidgets('${notice.name} shows a snack bar', (tester) async {
        await open(tester);
        h.notices.add(notice);
        await tester.pump();
        await tester.pump();
        expect(find.text(text), findsOneWidget);
      });
    }

    testWidgets('the same notice twice in a row shows once', (tester) async {
      Future<void> wait(int ms) async {
        for (var t = 0; t < ms; t += 100) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await open(tester);
      h.notices.add(SendNotice.rateLimited);
      await tester.pump();
      await wait(1000);
      h
        ..now = h.now.add(const Duration(seconds: 1))
        ..notices.add(SendNotice.rateLimited);
      await tester.pump();
      await wait(700);
      expect(find.text(en.chat_rate_limited), findsOneWidget);

      // Shown at 0 s, a snack bar is gone at about 4.6 s; one shown again
      // after 1 s would stay until about 5.9 s.
      await wait(3300);
      expect(find.text(en.chat_rate_limited), findsNothing);
    });

    testWidgets('a different notice replaces the shown one', (tester) async {
      await open(tester);
      h.notices.add(SendNotice.rateLimited);
      await tester.pump();
      h.notices.add(SendNotice.polishUsedUp);
      await tester.pumpAndSettle();
      expect(find.text(en.chat_polish_used_up), findsOneWidget);
      expect(find.text(en.chat_rate_limited), findsNothing);
    });
  });

  testWidgets('a minor is sent back to the list', (tester) async {
    await h.pump(tester, Routes.dmPath(kRoom, kPeer), ageBand: '13_17');
    expect(find.text('LIST'), findsOneWidget);
  });

  testWidgets('without a sender the text comes back', (tester) async {
    await h.pump(tester, Routes.dmPath(kRoom, kPeer), withSender: false);
    await tester.enterText(find.byType(TextField), 'hello');
    await tester.pump();
    await tester.tap(find.byTooltip(en.chat_send));
    await tester.pumpAndSettle();

    expect(find.text('hello'), findsOneWidget);
    expect(find.text(en.err_UNKNOWN), findsOneWidget);
  });

  testWidgets("the member's current name wins over the stored one", (
    tester,
  ) async {
    h.of(kDm).current = [SentEntry(theirs(1, nickname: 'Old name'))];
    await open(tester);
    expect(tester.widget<CourierCard>(find.byType(CourierCard)).name, 'Yuki');
  });

  testWidgets('presence changes do not rebuild the list', (tester) async {
    h.of(kDm).current = [SentEntry(theirs(1))];
    await open(tester);
    final rooms = h.container(tester).read(roomLiveProvider(kRoom).notifier)
      ..set(live(members));
    await tester.pumpAndSettle();
    final list = tester.widget(find.byType(MessageList));

    final away = live(members);
    rooms.set(
      RoomLive(
        roomId: kRoom,
        lastSeq: 2,
        status: away.status,
        memberCount: away.memberCount,
        capacity: away.capacity,
        isOwner: true,
        members: [
          for (final m in away.members) m.copyWith(presence: Presence.offline),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(identical(tester.widget(find.byType(MessageList)), list), isTrue);
  });
  group('report and block', () {
    testWidgets('long press on their card opens the message menu', (
      tester,
    ) async {
      h.of(kDm).current = [SentEntry(theirs(1)), SentEntry(mine(2))];
      await open(tester);

      await tester.longPress(find.byType(OwnBubble));
      await tester.pumpAndSettle();
      expect(find.text(en.safety_report_message), findsNothing);

      await tester.longPress(find.byType(CourierCard));
      await tester.pumpAndSettle();
      expect(find.text(en.safety_report_message), findsOneWidget);

      await tester.tap(find.text(en.safety_report_message));
      await tester.pumpAndSettle();
      expect(
        find.text('REPORT target=$kPeer&room=$kRoom&message=${idAt(1)}'),
        findsOneWidget,
      );
    });

    testWidgets('the menu offers report and block', (tester) async {
      await open(tester);

      await tester.tap(find.byKey(const Key('dm-menu')));
      await tester.pumpAndSettle();
      expect(find.text(en.safety_report), findsOneWidget);

      await tester.tap(find.text(en.safety_block));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(en.safety_block),
        ),
      );
      await tester.pumpAndSettle();

      expect(h.safety.calls, ['block:$kPeer']);
    });

    testWidgets('report from the menu carries no message', (tester) async {
      await open(tester);

      await tester.tap(find.byKey(const Key('dm-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(en.safety_report));
      await tester.pumpAndSettle();

      expect(find.text('REPORT target=$kPeer&room=$kRoom'), findsOneWidget);
    });
  });
  group('blocked bar', () {
    testWidgets('blocked: the bar replaces the input', (tester) async {
      h.safety.blocked.add(
        BlockedPerson(userId: kPeer, blockedAt: DateTime.utc(2026, 12)),
      );
      await open(tester);

      expect(find.byKey(const Key('blocked-bar')), findsOneWidget);
      expect(find.byType(InputBar), findsNothing);
      expect(find.byType(PhraseBar), findsNothing);
      expect(find.text(en.safety_blocked_bar), findsOneWidget);

      await tester.tap(find.byKey(const Key('blocked-bar-unblock')));
      await tester.pumpAndSettle();

      expect(h.safety.calls, ['unblock:$kPeer']);
      expect(find.byKey(const Key('blocked-bar')), findsNothing);
      expect(find.byType(InputBar), findsOneWidget);
    });

    testWidgets('blocking with the page open swaps the input at once', (
      tester,
    ) async {
      await open(tester);
      expect(find.byType(InputBar), findsOneWidget);

      await tester.tap(find.byKey(const Key('dm-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(en.safety_block));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(en.safety_block),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('blocked-bar')), findsOneWidget);
      expect(find.byType(InputBar), findsNothing);
    });
  });
  testWidgets('a peer leaving soon is tagged in the title', (tester) async {
    h.listRooms([
      room([
        seat(kMe, 1, nickname: 'Aki'),
        RoomMember(
          userId: kPeer,
          seatNo: 2,
          role: RoomRole.member,
          nickname: 'Yuki',
          petType: 'thinker_owl',
          leavingAt: DateTime.utc(2026, 12, 5),
        ),
      ]),
    ]);
    await open(tester);

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byKey(const Key('leaving-tag')),
      ),
      findsOneWidget,
    );
  });
}
