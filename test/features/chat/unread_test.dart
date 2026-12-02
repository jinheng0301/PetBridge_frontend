import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/chat_sync.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/application/conversation_entries.dart';
import 'package:petbridge/features/chat/application/unread.dart';
import 'package:petbridge/features/chat/data/chat_database.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';
import 'package:petbridge/features/chat/presentation/widgets/message_list.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';
import 'package:petbridge/features/room/data/room_repository.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';
import 'chat_fixtures.dart';
import 'chat_page_harness.dart';

const kRoom2 = 'r2';

Room roomOf(String id, List<String> others) => Room(
  id: id,
  isOwner: true,
  status: RoomStatus.open,
  memberCount: others.length + 1,
  capacity: 5,
  members: [
    const RoomMember(userId: kMe, seatNo: 1, role: RoomRole.owner),
    for (final (i, o) in others.indexed)
      RoomMember(userId: o, seatNo: i + 2, role: RoomRole.member),
  ],
);

void main() {
  late ChatDatabase db;
  late ChatStore store;

  /// What the store takes as now.
  late DateTime now;

  setUp(() {
    db = memoryDatabase();
    now = at(60);
    store = ChatStore(db, clock: () => now);
  });
  tearDown(() => db.close());

  Future<Map<String, int>> unread([String roomId = kRoom]) =>
      store.watchUnread(roomId).first;

  group('store', () {
    test('history fetched on a first sync counts when not answered', () async {
      // Arrived while signed out: the first sync of the room brings it.
      await store.saveSync(
        kRoom,
        RoomSync(synced: true, cursor: idAt(9), baseline: idAt(9)),
      );
      await store.upsert([theirs(3), theirs(5)]);
      expect(await unread(), {kPeer: 2});
    });

    test('only what came after my last message counts', () async {
      await store.upsert([theirs(1), theirs(2), mine(3), theirs(4)]);
      expect(await unread(), {kPeer: 1});
      await store.upsert([mine(5)]);
      expect(await unread(), isEmpty);
    });

    test('my last message counts per conversation', () async {
      await store.upsert([
        mine(5),
        theirs(2, conversation: kNotice),
        theirs(3, conversation: kNotice),
      ]);
      expect(await unread(), {'room': 2});
    });

    test('nothing older than 7 days counts', () async {
      now = at(0).add(const Duration(days: 7, minutes: 5));
      await store.upsert([theirs(1), theirs(4), theirs(6), theirs(9)]);
      expect(await unread(), {kPeer: 2});
    });

    test('own messages never count', () async {
      await store.upsert([mine(3), mine(4)]);
      expect(await unread(), isEmpty);
    });

    test('the read mark and my last message: the later one wins', () async {
      await store.upsert([theirs(6), theirs(7), mine(8), theirs(9)]);
      await store.markRead(kDm, idAt(7));
      expect(await unread(), {kPeer: 1});
      await store.markRead(kDm, idAt(9));
      expect(await unread(), isEmpty);
    });

    test('markRead never goes back', () async {
      await store.upsert([theirs(1), theirs(2), theirs(3), theirs(4)]);
      await store.markRead(kDm, idAt(3));
      expect(await unread(), {kPeer: 1});
      await store.markRead(kDm, idAt(1));
      expect(await unread(), {kPeer: 1});
      await store.markRead(kDm, idAt(3));
      expect(await unread(), {kPeer: 1});
      await store.markRead(kDm, idAt(4));
      expect(await unread(), isEmpty);
    });

    test('markRead keeps what else is known of the conversation', () async {
      await store.setReachedStart(kDm);
      await store.markRead(kDm, idAt(2));
      expect((await store.edge(kDm)).reachedStart, isTrue);
      await store.upsert([theirs(5)]);
      expect(await unread(), {kPeer: 1});
    });

    test('removed message lowers the count', () async {
      await store.upsert([theirs(1), theirs(2)]);
      expect(await unread(), {kPeer: 2});
      await store.remove(kRoom, idAt(2));
      expect(await unread(), {kPeer: 1});
    });

    test('leaving the room clears it', () async {
      await store.upsert([
        theirs(1),
        theirs(2, conversation: kNotice),
        theirs(1, conversation: const DmConversation(kRoom2, kPeer)),
      ]);
      await store.markRead(kDm, idAt(1));
      await store.deleteRoom(kRoom);
      expect(await unread(), isEmpty);
      expect(await unread(kRoom2), {kPeer: 1});
      // The read mark went with it too: nothing old stays marked.
      await store.upsert([theirs(1)]);
      expect(await unread(), {kPeer: 1});
    });

    test('rooms the user is no longer in are cleared by keepRooms', () async {
      await store.upsert([
        theirs(1),
        theirs(1, conversation: const DmConversation(kRoom2, kPeer)),
      ]);
      await store.keepRooms({kRoom2});
      expect(await unread(), isEmpty);
      expect(await unread(kRoom2), {kPeer: 1});
    });
  });

  group('providers', () {
    late MockRoomRepository repo;

    setUp(() => repo = MockRoomRepository());

    /// A container with [rooms] listed, kept alive by listening.
    Future<ProviderContainer> start(
      List<Room> rooms, {
      String ageBand = '18_plus',
    }) async {
      when(repo.listMine).thenAnswer((_) async => rooms);
      final container = ProviderContainer(
        overrides: [
          sessionControllerProvider.overrideWith(
            () => FakeSessionController(
              SessionReady(Me(id: kMe, onboarded: true, ageBand: ageBand)),
            ),
          ),
          roomRepositoryProvider.overrideWithValue(repo),
          wsClientProvider.overrideWithValue(null),
          chatStoreProvider.overrideWithValue(store),
        ],
      );
      addTearDown(container.dispose);
      container
        ..listen(unreadTotalProvider, (_, _) {})
        ..listen(otherRoomUnreadProvider(kRoom), (_, _) {})
        ..listen(unreadProvider(kDm), (_, _) {});
      await container.read(roomsProvider.future);
      return container;
    }

    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 50));

    test('member who left is not counted', () async {
      await store.upsert([
        theirs(1),
        theirs(2, conversation: const DmConversation(kRoom, 'gone')),
        theirs(3, conversation: kNotice),
      ]);
      final c = await start([
        roomOf(kRoom, [kPeer]),
      ]);
      await settle();
      expect(c.read(unreadProvider(kDm)), 1);
      // The row of 'gone' is not listed, so it is not in the sums either.
      expect(c.read(unreadInRoomProvider(kRoom)), 2);
      expect(c.read(unreadTotalProvider), 2);
    });

    test('minors only count the notices', () async {
      await store.upsert([theirs(1), theirs(3, conversation: kNotice)]);
      final c = await start([
        roomOf(kRoom, [kPeer]),
      ], ageBand: '13_17');
      await settle();
      expect(c.read(unreadInRoomProvider(kRoom)), 1);
    });

    test('the total covers both rooms', () async {
      await store.upsert([
        theirs(1),
        theirs(2, conversation: const DmConversation(kRoom2, kPeer)),
        theirs(3, conversation: const NoticeConversation(kRoom2)),
      ]);
      final c = await start([
        roomOf(kRoom, [kPeer]),
        roomOf(kRoom2, [kPeer]),
      ]);
      await settle();
      expect(c.read(unreadInRoomProvider(kRoom)), 1);
      expect(c.read(unreadInRoomProvider(kRoom2)), 2);
      expect(c.read(unreadTotalProvider), 3);
      expect(c.read(otherRoomUnreadProvider(kRoom)), isTrue);
      expect(c.read(otherRoomUnreadProvider(kRoom2)), isTrue);
    });

    test('no dot when only this room has unread', () async {
      await store.upsert([theirs(1)]);
      final c = await start([
        roomOf(kRoom, [kPeer]),
        roomOf(kRoom2, [kPeer]),
      ]);
      await settle();
      expect(c.read(otherRoomUnreadProvider(kRoom)), isFalse);
      expect(c.read(otherRoomUnreadProvider(kRoom2)), isTrue);
    });

    test('a read mark lowers the totals', () async {
      await store.upsert([theirs(1), theirs(2)]);
      final c = await start([
        roomOf(kRoom, [kPeer]),
      ]);
      await settle();
      expect(c.read(unreadTotalProvider), 2);
      await store.markRead(kDm, idAt(2));
      await settle();
      expect(c.read(unreadTotalProvider), 0);
    });

    test('99+', () {
      expect(unreadLabel(5), '5');
      expect(unreadLabel(99), '99');
      expect(unreadLabel(100), '99+');
      expect(unreadLabel(1234), '99+');
    });
  });

  group('page', () {
    late MockChatSync sync;
    late FakeEntries entries;

    setUp(() {
      sync = MockChatSync();
      entries = FakeEntries();
      registerFallbackValue(kDm);
      when(() => sync.openConversation(any())).thenAnswer((_) async {});
      when(() => sync.loadOlder(any())).thenAnswer((_) async => false);
    });
    tearDown(() => entries.close());

    Future<void> pump(WidgetTester tester) => pumpLocalized(
      tester,
      Scaffold(
        body: MessageList(
          conversation: kDm,
          itemBuilder: (_, entry, {required deliver}) =>
              const SizedBox(height: 40),
        ),
      ),
      overrides: [
        chatStoreProvider.overrideWithValue(store),
        chatSyncProvider.overrideWithValue(sync),
        conversationEntriesProvider.overrideWith((ref, c) => entries.stream()),
      ],
    );

    Future<void> later(WidgetTester tester) async {
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      // Lets the scroll to the new line end.
      await tester.pumpAndSettle();
    }

    /// Stores [messages] and shows everything stored.
    Future<void> arrive(WidgetTester tester, List<ChatMessage> messages) async {
      final all = await tester.runAsync(() async {
        await store.upsert(messages);
        return [
          for (final e in await store.watch(kDm).first)
            if (e is SentEntry) e,
        ];
      });
      entries.set(all!);
      await later(tester);
    }

    Future<int> count(WidgetTester tester) async =>
        (await tester.runAsync(unread))?[kPeer] ?? 0;

    testWidgets('visible page marks read, background does not', (tester) async {
      await pump(tester);
      await arrive(tester, [theirs(1), theirs(2)]);
      expect(await count(tester), 0);

      // In the background: what arrives stays unread.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await arrive(tester, [theirs(3), theirs(4)]);
      expect(await count(tester), 2);

      // Back: what was shown meanwhile is read.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await later(tester);
      expect(await count(tester), 0);

      // Visible again: a new one is read as it arrives.
      await arrive(tester, [theirs(5)]);
      expect(await count(tester), 0);
    });

    testWidgets('another page on top does not mark read', (tester) async {
      await pump(tester);
      await arrive(tester, [theirs(1)]);
      final navigator = tester.state<NavigatorState>(find.byType(Navigator))
        ..push(MaterialPageRoute<void>(builder: (_) => const Text('OVER')));
      await tester.pumpAndSettle();

      await arrive(tester, [theirs(2)]);
      expect(await count(tester), 1);

      navigator.pop();
      await tester.pumpAndSettle();
      await later(tester);
      expect(await count(tester), 0);
    });

    testWidgets('an own newest message marks everything above it read', (
      tester,
    ) async {
      await pump(tester);
      await arrive(tester, [theirs(1), theirs(2), mine(3)]);
      // The list shows everything, so the mark is the newest id.
      expect(await count(tester), 0);
    });
  });
}
