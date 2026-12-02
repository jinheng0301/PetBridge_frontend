import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/app/app.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/data/chat_database.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';
import 'package:petbridge/features/chat/presentation/chat_tab.dart';
import 'package:petbridge/features/pet/presentation/pet_catalog.dart';
import 'package:petbridge/features/pet/presentation/pet_view.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/room_live.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';
import 'package:petbridge/features/room/data/room_repository.dart';
import 'package:petbridge/features/safety/data/safety_repository.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';
import 'chat_fixtures.dart';

RoomMember seat(String id, int no, {String? nickname, String? petType}) =>
    RoomMember(
      userId: id,
      seatNo: no,
      role: no == 1 ? RoomRole.owner : RoomRole.member,
      nickname: nickname,
      petType: petType ?? 'thinker_owl',
    );

Room room(String id, List<RoomMember> members, {bool owner = true}) => Room(
  id: id,
  isOwner: owner,
  status: RoomStatus.open,
  memberCount: members.length,
  capacity: 5,
  members: members,
);

ChatMessage msg(
  String sender,
  int minute, {
  Conversation? conversation,
  String text = 'hello',
  String? nickname,
}) => ChatMessage(
  id: idAt(minute),
  conversation: conversation ?? DmConversation(kRoom, sender),
  senderId: sender,
  senderNickname: nickname,
  mine: sender == kMe,
  kind: MessageKind.text,
  srcLang: 'en',
  text: text,
  polishRequested: false,
  createdAt: at(minute),
);

void main() {
  late MockRoomRepository repo;
  late FakeSafetyRepository safety;
  late ChatDatabase db;
  late ChatStore store;
  late GoRouter router;
  var now = at(120).toLocal();

  setUp(() {
    repo = MockRoomRepository();
    safety = FakeSafetyRepository();
    db = memoryDatabase();
    store = ChatStore(db, clock: () => now);
    now = at(120).toLocal();
  });
  tearDown(() => db.close());

  /// Lets the store's streams deliver, then the frames that follow.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pump(
    WidgetTester tester, {
    String ageBand = '18_plus',
    Locale locale = const Locale('en'),
    Size? size,
  }) async {
    if (size != null) {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    router = GoRouter(
      initialLocation: Routes.homeChat,
      routes: [
        GoRoute(path: Routes.homeChat, builder: (_, _) => const ChatTab()),
        GoRoute(path: Routes.join, builder: (_, _) => const Text('JOIN')),
        GoRoute(path: Routes.homeBag, builder: (_, _) => const Text('BAG')),
        GoRoute(
          path: Routes.roomNotice,
          builder: (_, s) => Text('NOTICE ${s.pathParameters['id']}'),
        ),
        GoRoute(
          path: Routes.roomDm,
          builder: (_, s) => Text(
            'DM ${s.pathParameters['id']} ${s.pathParameters['userId']}',
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionControllerProvider.overrideWith(
            () => FakeSessionController(
              SessionReady(Me(id: kMe, onboarded: true, ageBand: ageBand)),
            ),
          ),
          roomRepositoryProvider.overrideWithValue(repo),
          wsClientProvider.overrideWithValue(null),
          chatStoreProvider.overrideWithValue(store),
          clockProvider.overrideWithValue(() => now),
          safetyRepositoryProvider.overrideWithValue(safety),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: locale,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await settle(tester);
  }

  /// Drift works in real time: the store is only reached through runAsync.
  Future<void> seed(WidgetTester tester, List<ChatMessage> messages) async {
    await tester.runAsync(() => store.upsert(messages));
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(ChatTab)));

  void listRooms(List<Room> rooms) =>
      when(repo.listMine).thenAnswer((_) async => rooms);

  final duo = [
    seat(kMe, 1, nickname: 'Aki'),
    seat('a', 2, nickname: 'Yuki'),
    seat('b', 3, nickname: 'Minjun'),
  ];

  testWidgets('previews: peers without a name, notices with the sender', (
    tester,
  ) async {
    listRooms([room(kRoom, duo)]);
    await seed(tester, [
      msg('a', 1, text: 'tomorrow?'),
      msg(
        'b',
        3,
        conversation: const NoticeConversation(kRoom),
        text: 'ship it',
        nickname: 'Minjun',
      ),
    ]);
    await pump(tester);

    expect(
      find.text(en.chat_preview_from('Minjun', 'ship it')),
      findsOneWidget,
    );
    expect(find.text('tomorrow?'), findsOneWidget);
    expect(find.text(en.chat_no_messages), findsOneWidget);
  });

  testWidgets('own messages preview with "You:"', (tester) async {
    listRooms([room(kRoom, duo)]);
    await seed(tester, [
      msg(kMe, 1, conversation: const NoticeConversation(kRoom), text: 'hi'),
      msg(kMe, 2, conversation: const DmConversation(kRoom, 'a'), text: 'ok'),
    ]);
    await pump(tester);

    expect(find.text(en.chat_preview_mine('hi')), findsOneWidget);
    expect(find.text(en.chat_preview_mine('ok')), findsOneWidget);
  });

  testWidgets('time: HH:mm today, a short date otherwise', (tester) async {
    listRooms([room(kRoom, duo)]);
    await seed(tester, [msg('a', 1)]);
    await pump(tester);
    expect(find.text(DateFormat.Hm().format(at(1).toLocal())), findsOneWidget);

    now = at(1).toLocal().add(const Duration(days: 3));
    await tester.pumpWidget(const SizedBox());
    await pump(tester);
    expect(
      find.text(DateFormat.Md('en').format(at(1).toLocal())),
      findsOneWidget,
    );
  });

  testWidgets('offline members sleep, the others are awake', (tester) async {
    listRooms([room(kRoom, duo)]);
    await pump(tester);
    // Before a snapshot presence is unknown: drawn awake.
    expect(
      tester.widgetList<PetView>(find.byType(PetView)).map((p) => p.pose),
      [PetPose.idle, PetPose.idle],
    );

    container(tester)
        .read(roomLiveProvider(kRoom).notifier)
        .set(
          RoomLive(
            roomId: kRoom,
            lastSeq: 1,
            status: RoomStatus.open,
            memberCount: 3,
            capacity: 5,
            isOwner: true,
            members: [
              for (final m in duo)
                LiveMember(
                  userId: m.userId,
                  nickname: m.nickname,
                  petType: m.petType,
                  seatNo: m.seatNo,
                  role: m.role,
                  presence: m.userId == 'a'
                      ? Presence.offline
                      : Presence.online,
                ),
            ],
          ),
        );
    await settle(tester);

    expect(
      tester.widgetList<PetView>(find.byType(PetView)).map((p) => p.pose),
      [PetPose.sleep, PetPose.idle],
    );
  });

  testWidgets('an empty nickname falls back to the pet name', (tester) async {
    listRooms([
      room(kRoom, [seat(kMe, 1), seat('a', 2)]),
    ]);
    await pump(tester);
    expect(find.text(petNameOfOwl), findsOneWidget);
  });

  testWidgets('tapping rows opens the notice and the private chat', (
    tester,
  ) async {
    listRooms([room(kRoom, duo)]);
    await pump(tester);

    await tester.tap(find.text(en.chat_notice_title));
    await settle(tester);
    expect(find.text('NOTICE $kRoom'), findsOneWidget);

    router.go(Routes.homeChat);
    await settle(tester);
    await tester.tap(find.text('Yuki'));
    await settle(tester);
    expect(find.text('DM $kRoom a'), findsOneWidget);
  });

  testWidgets('rows are at least 48 high and carry a label', (tester) async {
    listRooms([room(kRoom, duo)]);
    await seed(tester, [msg('a', 1, text: 'tomorrow?')]);
    await pump(tester);

    for (final name in ['Yuki', en.chat_notice_title]) {
      final row = find.ancestor(
        of: find.text(name),
        matching: find.byType(InkWell),
      );
      expect(tester.getSize(row.first).height, greaterThanOrEqualTo(48));
    }
    expect(find.bySemanticsLabel('Yuki. tomorrow?'), findsOneWidget);
  });

  testWidgets('solo: invite and code buttons, notice row still opens', (
    tester,
  ) async {
    listRooms([
      room(kRoom, [seat(kMe, 1, nickname: 'Aki')]),
    ]);
    await pump(tester);

    expect(find.text(en.chat_solo_body), findsOneWidget);
    await tester.tap(find.text(en.room_join_button));
    await settle(tester);
    expect(find.text('JOIN'), findsOneWidget);

    router.go(Routes.homeChat);
    await settle(tester);
    await tester.tap(find.text(en.room_invite));
    await settle(tester);
    expect(find.text('BAG'), findsOneWidget);

    router.go(Routes.homeChat);
    await settle(tester);
    await tester.tap(find.text(en.chat_notice_title));
    await settle(tester);
    expect(find.text('NOTICE $kRoom'), findsOneWidget);
  });

  testWidgets('minors see only the notice row', (tester) async {
    listRooms([room(kRoom, duo)]);
    await pump(tester, ageBand: '13_17');
    expect(find.text(en.chat_notice_title), findsOneWidget);
    expect(find.text('Yuki'), findsNothing);
  });

  testWidgets('rooms loading shows a spinner', (tester) async {
    final gate = Completer<List<Room>>();
    when(repo.listMine).thenAnswer((_) => gate.future);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionControllerProvider.overrideWith(
            () => FakeSessionController(
              const SessionReady(Me(id: kMe, onboarded: true)),
            ),
          ),
          roomRepositoryProvider.overrideWithValue(repo),
          wsClientProvider.overrideWithValue(null),
          chatStoreProvider.overrideWithValue(store),
        ],
        child: const MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ChatTab(),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    gate.complete([room(kRoom, duo)]);
    await settle(tester);
    expect(find.text(en.chat_notice_title), findsOneWidget);
  });

  testWidgets('a failed first load shows retry', (tester) async {
    var calls = 0;
    when(repo.listMine).thenAnswer((_) async {
      if (calls++ == 0) throw const AppFailure(AppFailure.network);
      return [room(kRoom, duo)];
    });
    await pump(tester);
    expect(find.text(en.common_retry), findsOneWidget);

    await tester.tap(find.text(en.common_retry));
    await settle(tester);
    expect(find.text(en.chat_notice_title), findsOneWidget);
  });

  testWidgets('switching room changes the shared selection', (tester) async {
    final other = [
      seat('z', 1, nickname: 'Zed'),
      seat(kMe, 2, nickname: 'Aki'),
    ];
    listRooms([room(kRoom, duo), room('r2', other, owner: false)]);
    await pump(tester);
    expect(container(tester).read(selectedRoomProvider)!.id, kRoom);
    expect(find.text('Yuki'), findsOneWidget);

    await tester.tap(find.byKey(const Key('room-switch')));
    await settle(tester);
    expect(container(tester).read(selectedRoomProvider)!.id, 'r2');
    expect(find.text('Zed'), findsOneWidget);
    expect(find.text('Yuki'), findsNothing);
  });

  testWidgets('every language fits in 360 wide', (tester) async {
    listRooms([room(kRoom, duo)]);
    await seed(tester, [
      msg('a', 1, text: 'A very long message ' * 10),
      msg(
        'b',
        2,
        conversation: const NoticeConversation(kRoom),
        text: 'Another very long notice ' * 10,
        nickname: 'Nickname that is quite long',
      ),
    ]);
    for (final locale in AppLocalizations.supportedLocales) {
      await tester.pumpWidget(const SizedBox());
      await pump(tester, locale: locale, size: const Size(360, 640));
      expect(tester.takeException(), isNull, reason: '$locale');
      expect(find.byType(ChatTab), findsOneWidget);
    }
  });

  testWidgets('rows show their unread count, 99+ at most', (tester) async {
    listRooms([room(kRoom, duo)]);
    await seed(tester, [
      msg('a', 1),
      for (var i = 2; i < 103; i++)
        msg(
          'b',
          i,
          conversation: const NoticeConversation(kRoom),
          nickname: 'Minjun',
        ),
    ]);
    await pump(tester);

    Text label(String key) => tester.widget<Text>(
      find.descendant(
        of: find.byKey(Key('chat-unread-$key')),
        matching: find.byType(Text),
      ),
    );
    expect(label('a').data, '1');
    expect(label('room').data, '99+');
    expect(find.byKey(const Key('chat-unread-b')), findsNothing);
  });

  testWidgets('the other room with unread shows a dot on the switch', (
    tester,
  ) async {
    listRooms([
      room(kRoom, duo),
      room('r2', [seat(kMe, 1), seat('a', 2)]),
    ]);
    await pump(tester);
    bool dot() => tester
        .widget<Badge>(find.byKey(const Key('room-switch-dot')))
        .isLabelVisible;
    expect(dot(), isFalse);

    await seed(tester, [
      msg('a', 1, conversation: const DmConversation('r2', 'a')),
    ]);
    await settle(tester);
    expect(dot(), isTrue);

    // Reading it away takes the dot away; unread in the room that is
    // shown does not bring it back.
    await tester.runAsync(
      () => store.markRead(const DmConversation('r2', 'a'), idAt(1)),
    );
    await seed(tester, [msg('a', 2)]);
    await settle(tester);
    expect(dot(), isFalse);
  });

  testWidgets('leaving the room takes its unread away', (tester) async {
    listRooms([room(kRoom, duo)]);
    await seed(tester, [msg('a', 1)]);
    await pump(tester);
    expect(find.byKey(const Key('chat-unread-a')), findsOneWidget);

    await tester.runAsync(() => store.deleteRoom(kRoom));
    await settle(tester);
    expect(find.byKey(const Key('chat-unread-a')), findsNothing);
  });
  testWidgets('a blocked peer shows "Blocked" and no unread count', (
    tester,
  ) async {
    safety.blocked.add(
      BlockedPerson(userId: 'a', blockedAt: DateTime.utc(2026, 12)),
    );
    listRooms([room(kRoom, duo)]);
    await seed(tester, [msg('b', 1)]);
    await pump(tester);

    expect(
      tester.widget<Text>(find.byKey(const Key('chat-preview-a'))).data,
      en.safety_blocked_preview,
    );
    expect(find.byKey(const Key('chat-unread-a')), findsNothing);
    expect(find.byKey(const Key('chat-unread-b')), findsOneWidget);
  });
}

/// The English name of `thinker_owl`, the pet the fixtures use.
String get petNameOfOwl => petName(en, 'thinker_owl');
