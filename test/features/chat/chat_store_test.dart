import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/data/chat_database.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';

import '../../helpers/fakes.dart';
import 'chat_fixtures.dart';

/// Hands out in-memory databases and records what was closed.
class FakeChatDatabases implements ChatDatabases {
  final Map<String, ChatDatabase> opened = {};
  final List<String> closed = [];
  Error? closeError;

  @override
  ChatDatabase open(String userId) =>
      opened.putIfAbsent(userId, memoryDatabase);

  @override
  Future<void> close(String userId) async {
    closed.add(userId);
    await opened.remove(userId)?.close();
    final error = closeError;
    if (error != null) throw error;
  }

  @override
  Future<void> delete(String userId) => close(userId);
}

void main() {
  late ChatDatabase db;
  late ChatStore store;

  setUp(() {
    db = memoryDatabase();
    store = ChatStore(db, clock: () => at(60));
  });

  tearDown(() => db.close());

  /// `id` of sent entries, `clientMsgId` of unsent ones.
  Future<List<String>> entries(Conversation c) async => [
    for (final e in await store.watch(c).first)
      switch (e) {
        SentEntry(:final message) => message.id,
        UnsentEntry(:final item) => item.clientMsgId,
      },
  ];

  Future<ChatMessage> single(Conversation c) async =>
      ((await store.watch(c).first).single as SentEntry).message;

  group('messages', () {
    test('every field survives the round trip', () async {
      final m = ChatMessage(
        id: idAt(1),
        conversation: kNotice,
        senderId: kPeer,
        senderNickname: 'Yuki',
        senderPet: 'fox',
        mine: false,
        kind: MessageKind.phrase,
        phraseId: 'p1',
        srcLang: 'ja',
        text: 'やあ',
        clientMsgId: 'c9',
        polishRequested: true,
        createdAt: DateTime.utc(2026, 11, 25, 9, 1, 2, 3, 4),
        delivery: const ChatDelivery(
          id: 'd9',
          targetLang: 'zh-Hant',
          baseText: '嗨',
          translation: TranslationStatus.done,
          polishedText: '嗨！',
          polish: PolishStatus.done,
        ),
      );
      await store.upsert([m]);

      final got = await single(kNotice);
      expect(got.id, m.id);
      expect(got.conversation, m.conversation);
      expect(got.senderId, m.senderId);
      expect(got.senderNickname, m.senderNickname);
      expect(got.senderPet, m.senderPet);
      expect(got.mine, m.mine);
      expect(got.kind, m.kind);
      expect(got.phraseId, m.phraseId);
      expect(got.srcLang, m.srcLang);
      expect(got.text, m.text);
      expect(got.clientMsgId, m.clientMsgId);
      expect(got.polishRequested, m.polishRequested);
      expect(got.createdAt, m.createdAt);
      expect(got.delivery!.id, 'd9');
      expect(got.delivery!.targetLang, 'zh-Hant');
      expect(got.delivery!.baseText, '嗨');
      expect(got.delivery!.translation, TranslationStatus.done);
      expect(got.delivery!.polishedText, '嗨！');
      expect(got.delivery!.polish, PolishStatus.done);
    });

    test('dm from either side lands in one conversation', () async {
      await store.upsert([mine(2), theirs(1)]);
      expect(await entries(kDm), [idAt(1), idAt(2)]);
      expect(await entries(kNotice), isEmpty);
    });

    test('room message lands in notices', () async {
      await store.upsert([theirs(1, conversation: kNotice)]);
      expect(await entries(kNotice), [idAt(1)]);
      expect(await entries(kDm), isEmpty);
    });

    test('the same peer in another room is another conversation', () async {
      const other = DmConversation('r2', kPeer);
      await store.upsert([theirs(1), theirs(2, conversation: other)]);
      expect(await entries(kDm), [idAt(1)]);
      expect(await entries(other), [idAt(2)]);
    });

    test('upsert merges with the stored message and within a batch', () async {
      await store.upsert([theirs(1, delivery: delivery(baseText: 'hello'))]);
      await store.upsert([
        theirs(1, delivery: delivery(translation: TranslationStatus.pending)),
        theirs(
          2,
          delivery: delivery(baseText: 'bye', polish: PolishStatus.pending),
        ),
        theirs(2, delivery: delivery(baseText: 'bye')),
      ]);
      final got = await store.watch(kDm).first;
      final [a, b] = [for (final e in got) (e as SentEntry).message.delivery!];
      expect(a.translation, TranslationStatus.done);
      expect(a.baseText, 'hello');
      expect(b.polish, PolishStatus.pending);
    });

    test('a cleared nickname is stored', () async {
      await store.upsert([theirs(1)]);
      await store.upsert([theirs(1, nickname: null)]);
      expect((await single(kDm)).senderNickname, isNull);
    });

    test('removed id is not inserted again', () async {
      await store.upsert([theirs(1), theirs(2)]);
      await store.remove(kRoom, idAt(1));
      await store.upsert([theirs(1, delivery: delivery()), theirs(2)]);
      expect(await entries(kDm), [idAt(2)]);
    });

    test('an id removed before it arrived stays out', () async {
      await store.remove(kRoom, idAt(1));
      await store.upsert([theirs(1)]);
      expect(await entries(kDm), isEmpty);
    });

    test('a removal racing an insert wins', () async {
      await Future.wait([
        store.upsert([theirs(1)]),
        store.remove(kRoom, idAt(1)),
      ]);
      expect(await entries(kDm), isEmpty);
    });
  });

  group('outbox', () {
    test('items come back as stored, oldest first', () async {
      await store.addOutbox(unsent('b', minute: 2));
      await store.addOutbox(unsent('c', minute: 1, conversation: kNotice));
      await store.addOutbox(unsent('a', minute: 2));
      final items = await store.outbox();
      expect([for (final i in items) i.clientMsgId], ['c', 'b', 'a']);
      final first = items.first;
      expect(first.conversation, kNotice);
      expect(first.kind, MessageKind.text);
      expect(first.text, 'hello');
      expect(first.phraseId, isNull);
      expect(first.polish, isFalse);
      expect(first.createdAt, at(1));
      expect(first.state, OutboxState.queued);
      expect(first.attempts, 0);
    });

    test('update replaces the state, including back to no error', () async {
      await store.addOutbox(unsent('c1'));
      await store.updateOutbox(
        unsent(
          'c1',
          state: OutboxState.failed,
          attempts: 2,
          errorCode: 'RATE_LIMITED',
          errorReason: 'notice_daily',
        ),
      );
      var item = (await store.outboxItem('c1'))!;
      expect(item.state, OutboxState.failed);
      expect(item.attempts, 2);
      expect(item.errorCode, 'RATE_LIMITED');
      expect(item.errorReason, 'notice_daily');

      await store.updateOutbox(unsent('c1'));
      item = (await store.outboxItem('c1'))!;
      expect(item.state, OutboxState.queued);
      expect(item.attempts, 0);
      expect(item.errorCode, isNull);
      expect(item.errorReason, isNull);
    });

    test('update does not bring back an item that is gone', () async {
      await store.addOutbox(unsent('c1'));
      await store.upsert([mine(1, clientMsgId: 'c1')]);
      await store.updateOutbox(unsent('c1', state: OutboxState.failed));
      expect(await store.outboxItem('c1'), isNull);
    });

    test('removeOutbox drops only that item', () async {
      await store.addOutbox(unsent('a'));
      await store.addOutbox(unsent('b'));
      await store.removeOutbox('a');
      expect((await store.outbox()).single.clientMsgId, 'b');
    });

    test('own echo removes its outbox row', () async {
      await store.addOutbox(unsent('c1'));
      await store.addOutbox(unsent('c2'));
      await store.upsert([mine(1, clientMsgId: 'c1')]);
      expect(await entries(kDm), [idAt(1), 'c2']);
    });

    test("another user's client id leaves the outbox alone", () async {
      await store.addOutbox(unsent('c9'));
      await store.upsert([theirs(1, clientMsgId: 'c9')]);
      expect(await store.outboxItem('c9'), isNotNull);
    });

    test('an echo of a removed message still clears the outbox', () async {
      await store.addOutbox(unsent('c1'));
      await store.remove(kRoom, idAt(1));
      await store.upsert([mine(1, clientMsgId: 'c1')]);
      expect(await entries(kDm), isEmpty);
    });
  });

  group('reconcile', () {
    test("deletes only others' messages inside the range", () async {
      const elsewhere = DmConversation('r2', kPeer);
      await store.upsert([
        theirs(1),
        theirs(2),
        theirs(3, conversation: kNotice),
        theirs(4, conversation: elsewhere),
        mine(5),
        theirs(6),
        theirs(7),
      ]);
      await store.reconcile(kRoom, from: idAt(2), to: idAt(6), keep: {});
      expect(await entries(kDm), [idAt(1), idAt(5), idAt(7)]);
      expect(await entries(kNotice), isEmpty);
      expect(await entries(elsewhere), [idAt(4)]);
    });

    test('keeps the listed ids', () async {
      await store.upsert([theirs(1), theirs(2), theirs(3)]);
      await store.reconcile(
        kRoom,
        from: idAt(1),
        to: idAt(3),
        keep: {idAt(1), idAt(3)},
      );
      expect(await entries(kDm), [idAt(1), idAt(3)]);
    });

    test('can be limited to one conversation', () async {
      await store.upsert([theirs(1), theirs(2, conversation: kNotice)]);
      await store.reconcile(
        kRoom,
        conversation: kNotice,
        from: idAt(0),
        to: idAt(9),
        keep: {},
      );
      expect(await entries(kDm), [idAt(1)]);
      expect(await entries(kNotice), isEmpty);
    });
  });

  group('watch', () {
    test('lists sent by id then unsent', () async {
      await store.addOutbox(unsent('late', minute: 9));
      await store.addOutbox(unsent('early'));
      await store.upsert([theirs(3), mine(1), theirs(2)]);
      expect(await entries(kDm), [idAt(1), idAt(2), idAt(3), 'early', 'late']);
    });

    test('emits on every change until the store closes', () async {
      final seen = <int>[];
      final done = Completer<void>();
      store.watch(kDm).listen((e) => seen.add(e.length), onDone: done.complete);
      await pumpEventQueue();
      await store.upsert([theirs(1)]);
      await pumpEventQueue();
      await store.addOutbox(unsent('c1'));
      await pumpEventQueue();
      // One transaction: the bubble is never missing and never doubled.
      await store.upsert([mine(2, clientMsgId: 'c1')]);
      await pumpEventQueue();
      expect(seen, [0, 1, 2, 2]);

      await db.close();
      await done.future;
      expect(seen, hasLength(4));
    });

    test('a paused listener does not hold up closing', () async {
      final sub = store.watch(kDm).listen((_) {})..pause();
      await pumpEventQueue();
      await store.upsert([theirs(1)]);
      await db.close().timeout(const Duration(seconds: 1));
      await sub.cancel();
    });

    test('a listener paused for a while gets only the latest', () async {
      final seen = <int>[];
      final sub = store.watch(kDm).listen((e) => seen.add(e.length));
      await pumpEventQueue();
      sub.pause();
      await store.upsert([theirs(1)]);
      await pumpEventQueue();
      await store.upsert([theirs(2)]);
      await pumpEventQueue();
      await store.upsert([theirs(3)]);
      await pumpEventQueue();
      sub.resume();
      await pumpEventQueue();
      expect(seen, [0, 3]);
      await sub.cancel();
    });

    test('watchLast has the newest of each conversation', () async {
      await store.upsert([
        theirs(1),
        mine(2),
        theirs(3, conversation: kNotice),
        theirs(4, conversation: const DmConversation(kRoom, 'other')),
        theirs(5, conversation: const DmConversation('r2', kPeer)),
      ]);
      final last = await store.watchLast(kRoom).first;
      expect(
        {for (final e in last.entries) e.key: e.value.id},
        {kPeer: idAt(2), 'room': idAt(3), 'other': idAt(4)},
      );
    });
  });

  group('sync state', () {
    test('an unknown room is not synced', () async {
      final s = await store.sync(kRoom);
      expect(s.synced, isFalse);
      expect(s.cursor, isNull);
      expect(s.baseline, isNull);
    });

    test('is saved per room and can go back to empty', () async {
      await store.saveSync(
        kRoom,
        RoomSync(synced: true, cursor: idAt(2), baseline: idAt(1)),
      );
      final s = await store.sync(kRoom);
      expect(s.synced, isTrue);
      expect(s.cursor, idAt(2));
      expect(s.baseline, idAt(1));
      expect((await store.sync('r2')).synced, isFalse);

      await store.saveSync(kRoom, const RoomSync(synced: true));
      expect((await store.sync(kRoom)).synced, isTrue);
      expect((await store.sync(kRoom)).cursor, isNull);
    });

    test('oldestUnsettled ignores messages before since', () async {
      final pending = delivery(translation: TranslationStatus.pending);
      await store.upsert([
        theirs(1, delivery: pending),
        mine(2),
        theirs(3, delivery: delivery()),
        theirs(4, delivery: delivery(polish: PolishStatus.pending)),
        theirs(5, delivery: pending),
        theirs(6, delivery: delivery(translation: TranslationStatus.failed)),
        theirs(7, delivery: delivery(polish: PolishStatus.fallback)),
      ]);
      expect(await store.oldestUnsettled(kRoom, at(0)), idAt(1));
      expect(await store.oldestUnsettled(kRoom, at(2)), idAt(4));
      expect(await store.oldestUnsettled(kRoom, at(5)), idAt(5));
      expect(await store.oldestUnsettled(kRoom, at(6)), idAt(6));
      expect(await store.oldestUnsettled(kRoom, at(7)), isNull);
      expect(await store.oldestUnsettled('r2', at(0)), isNull);
    });

    test('apply is all or nothing', () async {
      await store.upsert([theirs(1)]);
      // Nothing may be written once the last statement fails.
      await db.customStatement('DROP TABLE room_sync');

      await expectLater(
        store.apply(
          kRoom,
          [
            ChatRange(
              messages: [theirs(2)],
              ids: {idAt(2)},
              from: idAt(0),
              to: idAt(3),
            ),
          ],
          arrived: const {},
          sync: const RoomSync(synced: true),
        ),
        throwsA(anything),
      );

      expect((await store.edge(kDm)).oldest, idAt(1));
      expect(await store.newestId(kRoom), idAt(1));
    });

    test('newestId and oldestId are the ends of the room', () async {
      expect(await store.newestId(kRoom), isNull);
      expect(await store.oldestId(kRoom), isNull);
      await store.upsert([
        theirs(3),
        mine(5, conversation: kNotice),
        theirs(1, conversation: const NoticeConversation('r2')),
        theirs(9, conversation: const NoticeConversation('r2')),
      ]);
      expect(await store.newestId(kRoom), idAt(5));
      expect(await store.oldestId(kRoom), idAt(3));
    });

    test('edge knows the oldest id and the start per conversation', () async {
      expect(await store.edge(kDm), (oldest: null, reachedStart: false));
      await store.upsert([
        theirs(2),
        theirs(1),
        theirs(0, conversation: kNotice),
      ]);
      await store.setReachedStart(kDm);
      await store.setReachedStart(kDm);
      expect(await store.edge(kDm), (oldest: idAt(1), reachedStart: true));
      expect(await store.edge(kNotice), (oldest: idAt(0), reachedStart: false));
    });
  });

  group('cleaning up', () {
    Future<void> fill(String roomId, int minute) async {
      final c = NoticeConversation(roomId);
      await store.upsert([theirs(minute, conversation: c)]);
      await store.addOutbox(unsent('c-$roomId', conversation: c));
      await store.saveSync(roomId, RoomSync(synced: true, cursor: idAt(1)));
      await store.setReachedStart(c);
    }

    Future<bool> isEmpty(String roomId) async {
      final c = NoticeConversation(roomId);
      return (await entries(c)).isEmpty &&
          !(await store.sync(roomId)).synced &&
          !(await store.edge(c)).reachedStart;
    }

    test('deleteRoom clears messages outbox and sync', () async {
      await fill('r1', 1);
      await fill('r2', 2);
      await store.deleteRoom('r1');
      expect(await isEmpty('r1'), isTrue);
      expect(await entries(const NoticeConversation('r2')), [idAt(2), 'c-r2']);
      expect((await store.sync('r2')).synced, isTrue);
    });

    test('keepRooms drops other rooms', () async {
      await fill('r1', 1);
      await fill('r2', 2);
      await fill('r3', 3);
      await store.keepRooms({'r2'});
      expect(await isEmpty('r1'), isTrue);
      expect(await isEmpty('r3'), isTrue);
      expect(await entries(const NoticeConversation('r2')), [idAt(2), 'c-r2']);
      await store.keepRooms({});
      expect(await isEmpty('r2'), isTrue);
    });

    test('prune removes older than cutoff', () async {
      await store.upsert([
        theirs(1),
        theirs(2),
        theirs(3),
        theirs(4, conversation: kNotice),
      ]);
      await store.setReachedStart(kDm);
      await store.setReachedStart(kNotice);
      await store.prune(at(2));
      expect(await entries(kDm), [idAt(2), idAt(3)]);
      // The pruned part may still be on the server.
      expect((await store.edge(kDm)).reachedStart, isFalse);
      expect((await store.edge(kNotice)).reachedStart, isTrue);
    });
  });

  group('lifecycle', () {
    test('open prunes and requeues before anything else', () async {
      await store.upsert([theirs(1), theirs(50)]);
      for (final s in OutboxState.values) {
        await store.addOutbox(unsent(s.name, state: s));
      }

      final reopened = ChatStore(db)
        ..open(at(10).add(const Duration(days: 30)));
      final items = await reopened.outbox();
      expect(
        {for (final i in items) i.clientMsgId: i.state},
        {
          'queued': OutboxState.queued,
          'sending': OutboxState.queued,
          'failed': OutboxState.failed,
          'blocked': OutboxState.blocked,
        },
      );
      expect((await reopened.edge(kDm)).oldest, idAt(50));
    });

    test('open requeues even when pruning fails', () async {
      await store.addOutbox(unsent('c1', state: OutboxState.sending));
      await db.customStatement('DROP TABLE messages');
      final reopened = ChatStore(db)..open(at(0));
      expect((await reopened.outboxItem('c1'))!.state, OutboxState.queued);
    });

    test('a call made before the close still goes through', () async {
      final write = store.upsert([theirs(1)]);
      final read = store.newestId(kRoom);
      await db.close();
      await write;
      expect(await read, idAt(1));
    });

    test('calls after close do nothing', () async {
      await store.upsert([theirs(1)]);
      await db.close();

      store.open(at(0));
      await store.upsert([theirs(2)]);
      await store.remove(kRoom, idAt(1));
      await store.reconcile(kRoom, from: idAt(0), to: idAt(9), keep: {});
      await store.saveSync(kRoom, const RoomSync(synced: true));
      expect((await store.sync(kRoom)).synced, isFalse);
      expect(await store.oldestUnsettled(kRoom, at(0)), isNull);
      expect(await store.newestId(kRoom), isNull);
      expect(await store.edge(kDm), (oldest: null, reachedStart: false));
      await store.setReachedStart(kDm);
      expect(await store.watch(kDm).isEmpty, isTrue);
      expect(await store.watchLast(kRoom).isEmpty, isTrue);
      await store.addOutbox(unsent('c1'));
      await store.updateOutbox(unsent('c1'));
      await store.removeOutbox('c1');
      expect(await store.outboxItem('c1'), isNull);
      expect(await store.outbox(), isEmpty);
      await store.deleteRoom(kRoom);
      await store.keepRooms({});
      await store.prune(at(0));
    });

    test('a call caught by the close ends quietly', () async {
      final calls = Future.wait([
        store.upsert([theirs(1)]),
        store.reconcile(kRoom, from: idAt(0), to: idAt(9), keep: {}),
        store.deleteRoom(kRoom),
        store.prune(at(0)),
      ]);
      await db.close();
      await calls;
    });

    test('a failing call on an open store is reported', () async {
      await store.addOutbox(unsent('c1'));
      await expectLater(store.addOutbox(unsent('c1')), throwsA(anything));
    });
  });

  group('chatStoreProvider', () {
    late FakeChatDatabases databases;

    ProviderContainer container(FakeSessionController session) =>
        ProviderContainer.test(
          overrides: [
            sessionControllerProvider.overrideWith(() => session),
            chatDatabasesProvider.overrideWithValue(databases),
            clockProvider.overrideWithValue(() => at(60)),
          ],
        )..listen(chatStoreProvider, (_, _) {});

    setUp(() => databases = FakeChatDatabases());

    const alice = SessionReady(Me(id: 'alice', onboarded: true));
    const bob = SessionReady(Me(id: 'bob', onboarded: true));

    test('is null until the session is ready', () {
      final c = container(FakeSessionController(const SessionUnknown()));
      expect(c.read(chatStoreProvider), isNull);
    });

    test('follows the user and closes the previous database', () async {
      final session = FakeSessionController(alice);
      final c = container(session);
      final first = c.read(chatStoreProvider)!;
      expect(c.read(chatStoreProvider), same(first));

      session.current = bob;
      final second = c.read(chatStoreProvider)!;
      expect(second, isNot(same(first)));
      expect(databases.closed, ['alice']);

      session.current = const SessionUnauthenticated();
      expect(c.read(chatStoreProvider), isNull);
      expect(databases.closed, ['alice', 'bob']);
    });

    test('a close that fails is not an unhandled error', () async {
      databases.closeError = StateError('never opened');
      final session = FakeSessionController(alice);
      final c = container(session);
      expect(c.read(chatStoreProvider), isNotNull);
      session.current = const SessionUnauthenticated();
      expect(c.read(chatStoreProvider), isNull);
      await pumpEventQueue();
    });

    test('prunes and requeues when it opens', () async {
      final month = const Duration(days: 30).inMinutes;
      final seed = ChatStore(databases.open('alice'));
      await seed.upsert([theirs(59 - month), theirs(61 - month)]);
      await seed.addOutbox(unsent('c1', state: OutboxState.sending));

      final c = container(FakeSessionController(alice));
      final store = c.read(chatStoreProvider)!;
      expect((await store.edge(kDm)).oldest, idAt(61 - month));
      expect((await store.outboxItem('c1'))!.state, OutboxState.queued);
    });
  });

  group('blocking', () {
    ChatMessage from(String sender, int minute, Conversation c) => ChatMessage(
      id: idAt(minute),
      conversation: c,
      senderId: sender,
      senderNickname: 'N',
      mine: false,
      kind: MessageKind.text,
      srcLang: 'ja',
      text: 'hi',
      polishRequested: false,
      createdAt: at(minute),
    );

    test('removeFromSender deletes only that sender', () async {
      await store.upsert([
        theirs(1),
        theirs(2, conversation: kNotice),
        from('other', 3, kNotice),
        mine(4),
      ]);
      await store.addOutbox(unsent('c1'));

      await store.removeFromSender(kPeer);

      expect(await entries(kDm), [idAt(4), 'c1']);
      expect(await entries(kNotice), [idAt(3)]);
    });

    test('resetPeerHistory clears the room sync and that history', () async {
      const otherDm = DmConversation(kRoom, 'other');
      await store.upsert([
        mine(1),
        theirs(2, conversation: kNotice),
        from('other', 3, otherDm),
      ]);
      await store.addOutbox(unsent('c1'));
      await store.setReachedStart(kDm);
      await store.setReachedStart(kNotice);
      await store.setReachedStart(otherDm);
      await store.saveSync(kRoom, RoomSync(synced: true, cursor: idAt(3)));

      await store.resetPeerHistory(kRoom, kPeer);

      expect(await entries(kDm), ['c1']);
      expect(await entries(kNotice), isEmpty);
      expect(await entries(otherDm), [idAt(3)]);
      expect((await store.sync(kRoom)).synced, isFalse);
      expect((await store.edge(kDm)).reachedStart, isFalse);
      expect((await store.edge(kNotice)).reachedStart, isFalse);
      expect((await store.edge(otherDm)).reachedStart, isTrue);
    });

    test('resetPeerHistory keeps the baseline and read marks', () async {
      await store.upsert([theirs(1, conversation: kNotice)]);
      await store.saveSync(
        kRoom,
        RoomSync(synced: true, cursor: idAt(9), baseline: idAt(5)),
      );
      await store.markRead(kNotice, idAt(7));

      await store.resetPeerHistory(kRoom, kPeer);

      final sync = await store.sync(kRoom);
      expect(sync.synced, isFalse);
      expect(sync.cursor, isNull);
      expect(sync.baseline, idAt(5));
      // Read marks stay, so notices read before do not count again.
      await store.upsert([
        theirs(6, conversation: kNotice),
        theirs(8, conversation: kNotice),
      ]);
      expect((await store.watchUnread(kRoom).first)[kNotice.key], 1);
    });
  });
}
