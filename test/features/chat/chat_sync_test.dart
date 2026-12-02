import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/core/db/uuid_v7.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/realtime/ws_client.dart';
import 'package:petbridge/core/realtime/ws_frame.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/chat_sync.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/application/phrases_provider.dart';
import 'package:petbridge/features/chat/data/chat_database.dart';
import 'package:petbridge/features/chat/data/chat_repository.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';
import 'package:petbridge/features/room/data/room_repository.dart';

import '../../helpers/fakes.dart';
import '../room/fake_ws_client.dart';
import 'chat_fixtures.dart';

typedef _Call = ({
  String roomId,
  Conversation? conversation,
  String? before,
  String? after,
  int limit,
});

/// Answers like the server would from [server], at the time of the call.
class _FakeRepository implements ChatRepository {
  final _decoder = ApiChatRepository(Dio(), kMe);

  final server = <ChatMessage>[];

  /// Ids of [server] the app cannot decode.
  final undecodable = <String>{};
  final calls = <_Call>[];

  /// Runs between a call and its answer; may wait or throw.
  Future<void> Function(int call)? onList;

  @override
  Future<ChatPage> list(
    String roomId, {
    Conversation? conversation,
    String? before,
    String? after,
    int limit = 30,
  }) async {
    calls.add((
      roomId: roomId,
      conversation: conversation,
      before: before,
      after: after,
      limit: limit,
    ));
    final matching = [
      for (final m in server)
        if (m.conversation.roomId == roomId &&
            (conversation == null || m.conversation == conversation) &&
            (before == null || m.id.compareTo(before) < 0) &&
            (after == null || m.id.compareTo(after) > 0))
          m,
    ]..sort((a, b) => a.id.compareTo(b.id));
    final page = after != null
        ? matching.take(limit).toList()
        : matching.skip(_atLeast0(matching.length - limit)).toList();
    final answer = ChatPage(
      items: [
        for (final m in page)
          if (!undecodable.contains(m.id)) m,
      ],
      hasMore: matching.length > limit,
      ids: [for (final m in page) m.id],
    );
    await onList?.call(calls.length);
    return answer;
  }

  static int _atLeast0(int n) => n < 0 ? 0 : n;

  @override
  Future<PhraseBook?> phrases(String version) => throw UnimplementedError();

  @override
  ChatMessage? decode(Map<String, Object?> json) => _decoder.decode(json);

  @override
  Future<ChatMessage> send(OutboxItem item) => throw UnimplementedError();

  @override
  Future<ChatMessage> polish(String deliveryId) => throw UnimplementedError();
}

const _offline = AppFailure(AppFailure.network);

String _floor(DateTime t) => uuidV7Floor(t);

/// The start of a catch-up whose cursor is [idAt] of [minute].
String _startAt(int minute) =>
    _floor(at(minute).subtract(const Duration(seconds: 10)));

Future<void> _settle() => pumpEventQueue(times: 200);

void main() {
  late ChatDatabase db;
  late ChatStore store;
  late _FakeRepository repo;
  late StreamController<ChatSignal> signals;
  late ChatSync sync;
  late DateTime now;

  ChatSync make() => ChatSync(
    store: store,
    repository: repo,
    signals: signals.stream,
    clock: () => now,
  )..setRooms({kRoom});

  setUp(() {
    db = memoryDatabase();
    store = ChatStore(db);
    repo = _FakeRepository();
    signals = StreamController.broadcast(sync: true);
    now = at(60);
    sync = make();
  });

  tearDown(() async {
    sync.dispose();
    await signals.close();
    await db.close();
  });

  Future<List<ChatMessage>> stored([Conversation c = kDm]) async => [
    for (final entry in await store.watch(c).first)
      if (entry is SentEntry) entry.message,
  ];

  Future<List<String>> storedIds([Conversation c = kDm]) async => [
    for (final m in await stored(c)) m.id,
  ];

  Future<String?> cursor() async => (await store.sync(kRoom)).cursor;

  void frame(String t, Map<String, Object?> d) =>
      signals.add(ChatFrame(WsFrame(t, d: {'room_id': kRoom, ...d})));

  /// [m] is sent and delivered live.
  void live(ChatMessage m, {String t = 'message.new'}) {
    repo.server.add(m);
    frame(t, {'message': messageJson(m)});
  }

  void snapshot() => signals.add(const RoomSynced(kRoom));

  /// A room synced up to [minute] in an earlier run of the app.
  Future<void> syncedUpTo(int minute) => store.saveSync(
    kRoom,
    RoomSync(synced: true, cursor: idAt(minute), baseline: idAt(minute)),
  );

  /// Caught up and live, with nothing on the way.
  Future<void> caughtUp() async {
    snapshot();
    await _settle();
    repo.calls.clear();
  }

  group('first sync', () {
    test('takes newest 100 and sets cursor and baseline', () async {
      repo.server.addAll([for (var i = 0; i < 120; i++) theirs(i)]);

      await sync.catchUp(kRoom);

      expect(repo.calls, [
        (
          roomId: kRoom,
          conversation: null,
          before: null,
          after: null,
          limit: 100,
        ),
      ]);
      expect(await storedIds(), [for (var i = 20; i < 120; i++) idAt(i)]);
      final state = await store.sync(kRoom);
      expect(state.synced, isTrue);
      expect(state.cursor, idAt(119));
      expect(state.baseline, idAt(119));
      expect((await store.edge(kDm)).reachedStart, isFalse);
    });

    test('that is empty is remembered', () async {
      await sync.catchUp(kRoom);

      var state = await store.sync(kRoom);
      expect(state.synced, isTrue);
      expect(state.cursor, isNull);
      expect(state.baseline, isNull);

      // From the very beginning, not the newest page.
      repo.server.addAll([for (var i = 0; i < 120; i++) theirs(i)]);
      repo.calls.clear();
      await sync.catchUp(kRoom);

      expect(repo.calls.first.after, _floor(DateTime.utc(1970)));
      expect(await stored(), hasLength(120));
      state = await store.sync(kRoom);
      expect(state.cursor, idAt(119));
      expect(state.baseline, isNull);
    });

    test('fills the gap behind messages that are already here', () async {
      // Arrived live while every first sync so far had failed.
      await store.upsert([theirs(10)]);
      repo.server.addAll([for (var i = 0; i < 250; i++) theirs(i)]);

      await sync.catchUp(kRoom);

      expect(repo.calls.map((c) => c.before), [null, idAt(150), idAt(50)]);
      expect((await storedIds()).first, idAt(0));
      expect(await stored(), hasLength(250));
      final state = await store.sync(kRoom);
      expect(state.cursor, idAt(249));
      expect(state.baseline, idAt(249));
    });

    test('that fails is tried again as a first sync', () async {
      repo
        ..server.add(theirs(1))
        ..onList = (_) async => throw _offline;
      await sync.catchUp(kRoom);
      expect((await store.sync(kRoom)).synced, isFalse);

      repo.onList = null;
      await sync.catchUp(kRoom);

      expect(repo.calls.last.after, isNull);
      expect((await store.sync(kRoom)).cursor, idAt(1));
    });
  });

  group('forgetPeer', () {
    test('brings back what an unblocked peer sent', () async {
      repo.server.addAll([mine(1), theirs(2), theirs(3)]);
      await store.upsert([mine(1)]);
      await syncedUpTo(5);

      await sync.forgetPeer(kRoom, kPeer);
      await _settle();

      expect(await storedIds(), [idAt(1), idAt(2), idAt(3)]);
    });

    test('keeps the unread baseline', () async {
      repo.server.addAll([mine(1), theirs(2)]);
      await syncedUpTo(5);

      await sync.forgetPeer(kRoom, kPeer);
      await _settle();

      expect((await store.sync(kRoom)).baseline, idAt(5));
    });
  });

  group('catch-up', () {
    test('pages until has_more is false', () async {
      await syncedUpTo(0);
      repo.server.addAll([for (var i = 1; i <= 250; i++) theirs(i)]);

      await sync.catchUp(kRoom);

      expect(repo.calls.map((c) => c.after), [
        _startAt(0),
        idAt(100),
        idAt(200),
      ]);
      expect(repo.calls.map((c) => (c.limit, c.before, c.conversation)), {
        for (var i = 0; i < 3; i++) (100, null, null),
      });
      expect(await stored(), hasLength(250));
      final state = await store.sync(kRoom);
      expect(state.cursor, idAt(250));
      expect(state.baseline, idAt(0));
    });

    test('starts 10 s before the cursor', () async {
      await syncedUpTo(5);

      await sync.catchUp(kRoom);

      expect(
        repo.calls.single.after,
        _floor(at(5).subtract(const Duration(seconds: 10))),
      );
    });

    test('starts before the oldest unsettled message', () async {
      await syncedUpTo(5);
      final waiting = delivery(translation: TranslationStatus.pending);
      final messages = [
        theirs(1, delivery: delivery(baseText: 'ok')),
        theirs(2, delivery: waiting),
        theirs(3, delivery: waiting),
      ];
      await store.upsert(messages);
      repo.server.addAll(messages);

      await sync.catchUp(kRoom);

      expect(
        repo.calls.single.after,
        _floor(at(2).subtract(const Duration(milliseconds: 1))),
      );
    });

    test('unsettled older than 24 h is ignored', () async {
      await syncedUpTo(5);
      final message = theirs(
        1,
        delivery: delivery(translation: TranslationStatus.failed),
      );
      await store.upsert([message]);
      repo.server.add(message);
      now = at(1).add(const Duration(hours: 24, milliseconds: 1));

      await sync.catchUp(kRoom);

      expect(repo.calls.single.after, _startAt(5));
    });

    test('picks up a translation that landed meanwhile', () async {
      await syncedUpTo(5);
      await store.upsert([
        theirs(2, delivery: delivery(translation: TranslationStatus.pending)),
      ]);
      repo.server.add(theirs(2, delivery: delivery(baseText: 'done')));

      await sync.catchUp(kRoom);

      expect((await stored()).single.delivery!.baseText, 'done');
      // The look back does not move the cursor back.
      expect(await cursor(), idAt(5));
    });

    test('skips what it cannot decode and pages on', () async {
      await syncedUpTo(0);
      // Known from before, say from a newer version of the app.
      await store.upsert([theirs(50)]);
      repo.server.addAll([for (var i = 1; i <= 150; i++) theirs(i)]);
      repo.undecodable.addAll([
        for (var i = 50; i <= 100; i++) idAt(i),
        idAt(150),
      ]);

      await sync.catchUp(kRoom);

      expect(repo.calls.map((c) => c.after), [_startAt(0), idAt(100)]);
      expect(await storedIds(), [
        // 50 was here already and is not deleted.
        for (var i = 1; i <= 50; i++) idAt(i),
        for (var i = 101; i < 150; i++) idAt(i),
      ]);
      expect(await cursor(), idAt(150));
    });

    test('a look back that fails half way leaves no hole', () async {
      now = at(700);
      final pending = delivery(translation: TranslationStatus.pending);
      for (var i = 0; i < 400; i++) {
        repo.server.add(
          i % 10 == 0
              ? theirs(i, delivery: i == 0 ? pending : null)
              : theirs(i, conversation: kNotice),
        );
      }
      await caughtUp();
      await sync.openConversation(kDm);
      while (await sync.loadOlder(kDm)) {}
      final before = await storedIds(kNotice);
      expect(before.first, idAt(301));

      // Its translation lands while offline; the second page fails.
      signals.add(const RoomsStale(null));
      repo.server[0] = theirs(0, delivery: delivery(baseText: 'ok'));
      repo
        ..calls.clear()
        ..onList = (call) async {
          if (call == 2) throw _offline;
        };
      snapshot();
      await _settle();
      expect(repo.calls, hasLength(2));
      expect(await storedIds(kNotice), before);
      expect((await stored()).first.delivery!.translation, pending.translation);

      repo.onList = null;
      snapshot();
      await _settle();
      await sync.openConversation(kNotice);
      while (await sync.loadOlder(kNotice)) {}
      expect(await storedIds(kNotice), [
        for (final m in repo.server)
          if (m.conversation == kNotice) m.id,
      ]);
      expect((await stored()).first.delivery!.baseText, 'ok');
    });

    test('a first sync that fails half way stores nothing', () async {
      await store.upsert([theirs(10)]);
      repo
        ..server.addAll([for (var i = 0; i < 250; i++) theirs(i)])
        ..onList = (call) async {
          if (call == 2) throw _offline;
        };
      await sync.catchUp(kRoom);
      expect(await storedIds(), [idAt(10)]);

      repo.onList = null;
      await sync.catchUp(kRoom);
      expect(await stored(), hasLength(250));
    });

    test('of more messages than SQLite has variables', () async {
      await syncedUpTo(0);
      await store.upsert([theirs(20000)]);
      for (var i = 1; i <= 33500; i++) {
        if (i != 20000) repo.server.add(theirs(i));
      }

      await sync.catchUp(kRoom);

      expect(await cursor(), idAt(33500));
      expect(await stored(), hasLength(33499));
    }, timeout: const Timeout(Duration(minutes: 2)));

    test('a page that does not move on ends it', () async {
      await syncedUpTo(0);
      final stuck = _StuckRepository();
      final other = ChatSync(
        store: store,
        repository: stuck,
        signals: const Stream.empty(),
        clock: () => now,
      )..setRooms({kRoom});

      await other.catchUp(kRoom);

      expect(stuck.calls, hasLength(2));
      expect(await cursor(), idAt(0));
      other.dispose();
    });
  });

  group('cursor', () {
    test('live message moves it once caught up', () async {
      repo.server.add(theirs(1));
      await caughtUp();

      live(theirs(2));
      live(theirs(3, conversation: kNotice));
      await _settle();

      expect(await cursor(), idAt(3));
      expect((await store.sync(kRoom)).baseline, idAt(1));
      expect(await storedIds(), [idAt(1), idAt(2)]);
      expect(await storedIds(kNotice), [idAt(3)]);
      expect(repo.calls, isEmpty);
    });

    test('never moves back', () async {
      repo.server.add(theirs(5));
      await caughtUp();

      live(theirs(3));
      await _settle();
      expect(await cursor(), idAt(5));
      expect(await storedIds(), [idAt(3), idAt(5)]);

      // Nor when a catch-up finds nothing.
      repo.server.clear();
      snapshot();
      await _settle();
      expect(await cursor(), idAt(5));
    });

    test('only message.new moves it', () async {
      repo.server.add(theirs(1));
      await caughtUp();

      live(
        theirs(2, delivery: delivery(baseText: 'a')),
        t: 'message.translated',
      );
      live(
        theirs(3, delivery: delivery(baseText: 'b')),
        t: 'message.polished',
      );
      await _settle();

      expect(await cursor(), idAt(1));
      expect(await storedIds(), [idAt(1), idAt(2), idAt(3)]);
    });

    test('live message during catch-up does not skip the gap', () async {
      await syncedUpTo(1);
      repo.server.addAll([for (var i = 2; i <= 150; i++) theirs(i)]);
      final gate = Completer<void>();
      repo.onList = (call) async {
        if (call == 2) {
          await gate.future;
          throw _offline;
        }
      };
      snapshot();
      await _settle();
      expect(repo.calls, hasLength(2));

      live(theirs(200));
      await _settle();
      expect(await cursor(), idAt(1));
      gate.complete();
      await _settle();
      // The catch-up failed, so the live message may not count either.
      expect(await cursor(), idAt(1));
      live(theirs(201));
      await _settle();
      expect(await cursor(), idAt(1));

      repo
        ..onList = null
        ..calls.clear();
      snapshot();
      await _settle();
      expect(repo.calls.first.after, _startAt(1));
      expect(await stored(), hasLength(151));
      expect(await cursor(), idAt(201));
    });

    test('a catch-up ends at its last page, not at a live message', () async {
      await syncedUpTo(1);
      repo.server.add(theirs(2));
      final gate = Completer<void>();
      repo.onList = (_) => gate.future;
      snapshot();
      await _settle();

      live(theirs(9));
      await _settle();
      gate.complete();
      await _settle();
      expect(await cursor(), idAt(2));

      live(theirs(10));
      await _settle();
      expect(await cursor(), idAt(10));
    });

    test('live message while stale does not move it', () async {
      repo.server.add(theirs(1));
      await caughtUp();

      signals.add(const RoomsStale(null));
      live(theirs(2));
      await _settle();
      expect(await cursor(), idAt(1));

      snapshot();
      await _settle();
      expect(await cursor(), idAt(2));

      signals.add(const RoomsStale('another'));
      live(theirs(3));
      await _settle();
      expect(await cursor(), idAt(3));

      signals.add(const RoomsStale(kRoom));
      live(theirs(4));
      await _settle();
      expect(await cursor(), idAt(3));
    });

    test(
      'a saved cursor stays frozen after app start until caught up',
      () async {
        await syncedUpTo(1);

        live(theirs(2));
        await _settle();
        expect(await cursor(), idAt(1));
        expect(await storedIds(), [idAt(2)]);

        await caughtUp();
        expect(await cursor(), idAt(2));
        live(theirs(3));
        await _settle();
        expect(await cursor(), idAt(3));
      },
    );

    test('stays frozen when the room went stale during the catch-up', () async {
      await syncedUpTo(1);
      final gate = Completer<void>();
      repo.onList = (_) => gate.future;
      snapshot();
      await _settle();

      signals.add(const RoomsStale(null));
      gate.complete();
      await _settle();
      // The new connection's snapshot has not come yet.
      live(theirs(9));
      await _settle();
      expect(await cursor(), idAt(1));

      snapshot();
      await _settle();
      expect(await cursor(), idAt(9));
    });

    test('stays frozen when the room goes stale while storing', () async {
      repo.server.add(theirs(1));
      await caughtUp();

      live(theirs(2));
      signals.add(const RoomsStale(null));
      await _settle();

      expect(await storedIds(), [idAt(1), idAt(2)]);
      expect(await cursor(), idAt(1));
    });

    test('a failed catch-up of a caught-up room freezes it', () async {
      repo.server.add(theirs(1));
      await caughtUp();
      final gate = Completer<void>();
      repo.onList = (_) => gate.future;
      snapshot();
      await _settle();
      live(theirs(2));
      await _settle();
      expect(await cursor(), idAt(1));

      gate.completeError(_offline);
      await _settle();
      live(theirs(3));
      await _settle();
      expect(await cursor(), idAt(1));

      // Opening a conversation makes up for it.
      repo.onList = null;
      await sync.openConversation(kDm);
      live(theirs(4));
      await _settle();
      expect(await cursor(), idAt(4));
    });

    test('stays frozen after a catch-up without a snapshot', () async {
      // Live events are not known to flow yet, so some may be missed
      // between this catch-up and the snapshot.
      await syncedUpTo(1);
      await sync.catchUp(kRoom);

      live(theirs(9));
      await _settle();
      expect(await cursor(), idAt(1));
    });
  });

  group('reconcile', () {
    test("missing others' messages in the range are removed", () async {
      await syncedUpTo(5);
      final pending = delivery(translation: TranslationStatus.pending);
      await store.upsert([
        theirs(1),
        theirs(2, delivery: pending),
        theirs(3),
        mine(4),
        theirs(5, conversation: kNotice),
        theirs(6),
      ]);
      repo.server.addAll([
        theirs(2, delivery: pending),
        theirs(5, conversation: kNotice),
      ]);

      await sync.catchUp(kRoom);

      // 1 is before the range; 4 is the user's own; 3 and 6, the newest
      // one, were withdrawn.
      expect(await storedIds(), [idAt(1), idAt(2), idAt(4)]);
      expect(await storedIds(kNotice), [idAt(5)]);
    });

    test('an empty answer removes what was here when it was asked', () async {
      await syncedUpTo(5);
      await store.upsert([theirs(4), theirs(5)]);

      await sync.catchUp(kRoom);

      expect(await storedIds(), [idAt(4)]);
      expect(await cursor(), idAt(5));
    });

    test('messages that arrived during catch-up survive', () async {
      await syncedUpTo(5);
      await store.upsert([theirs(6)]);
      repo.server.add(theirs(8));
      final gate = Completer<void>();
      repo.onList = (_) => gate.future;
      snapshot();
      await _settle();

      // One with a smaller id that was committed late, one brand new.
      live(theirs(7));
      live(theirs(9));
      await _settle();
      gate.complete();
      await _settle();

      expect(await storedIds(), [idAt(7), idAt(8), idAt(9)]);
    });

    test('covers every page', () async {
      await syncedUpTo(0);
      await store.upsert([
        for (final i in [50, 100, 150, 250]) theirs(i),
      ]);
      repo.server.addAll([
        for (var i = 1; i <= 240; i++)
          if (i != 50 && i != 100 && i != 150) theirs(i),
      ]);

      await sync.catchUp(kRoom);

      final ids = await storedIds();
      expect(ids, hasLength(237));
      for (final i in [50, 100, 150, 250]) {
        expect(ids, isNot(contains(idAt(i))));
      }
    });

    test('failed page removes nothing and keeps the cursor', () async {
      await syncedUpTo(0);
      await store.upsert([theirs(50)]);
      repo
        ..server.addAll([
          for (var i = 1; i <= 150; i++)
            if (i != 50) theirs(i),
        ])
        ..onList = (call) async {
          if (call == 2) throw _offline;
        };

      await sync.catchUp(kRoom);

      expect(await storedIds(), [idAt(50)]);
      expect(await cursor(), idAt(0));
    });
  });

  group('signals', () {
    test('two snapshots in a row run one extra catch-up', () async {
      final gate = Completer<void>();
      repo.onList = (_) => gate.future;
      snapshot();
      await _settle();
      snapshot();
      snapshot();
      await _settle();
      expect(repo.calls, hasLength(1));

      gate.complete();
      await _settle();
      expect(repo.calls, hasLength(2));
    });

    test('rooms catch up side by side', () async {
      sync.setRooms({kRoom, 'r2'});
      final gate = Completer<void>();
      repo.onList = (_) => gate.future;
      snapshot();
      signals.add(const RoomSynced('r2'));
      await _settle();

      expect(repo.calls.map((c) => c.roomId), [kRoom, 'r2']);
      gate.complete();
      await _settle();
    });

    test('a failed catch-up is tried again at the next snapshot', () async {
      repo
        ..server.add(theirs(1))
        ..onList = (_) async => throw _offline;
      snapshot();
      await _settle();
      expect(await stored(), isEmpty);

      repo.onList = null;
      snapshot();
      await _settle();
      expect(await storedIds(), [idAt(1)]);
    });

    test('removed frame deletes and later events stay out', () async {
      await caughtUp();
      live(theirs(1));
      await _settle();

      frame('message.removed', {'message_id': idAt(1)});
      await _settle();
      expect(await stored(), isEmpty);

      live(theirs(1, delivery: delivery()), t: 'message.translated');
      await _settle();
      expect(await stored(), isEmpty);
    });

    test('a message removed during the catch-up stays out', () async {
      repo.server.add(theirs(1));
      final gate = Completer<void>();
      repo.onList = (_) => gate.future;
      snapshot();
      await _settle();

      frame('message.removed', {'message_id': idAt(1)});
      gate.complete();
      await _settle();
      expect(await stored(), isEmpty);
    });

    test('unknown message shape is ignored', () async {
      repo.server.add(theirs(1));
      await caughtUp();
      final good = messageJson(theirs(2));

      frame('message.new', {});
      frame('message.new', {'message': 'text'});
      frame('message.new', {
        'message': {...good, 'kind': 'sticker'},
      });
      frame('message.new', {
        'message': {...good, 'room_id': 'r2'},
      });
      frame('message.removed', {});
      frame('message.removed', {'message_id': 1});
      frame('message.future', {'message': good});
      signals.add(ChatFrame(WsFrame('message.new', d: {'message': good})));
      await _settle();

      expect(await storedIds(), [idAt(1)]);
      expect(await cursor(), idAt(1));
    });
  });

  group('openConversation', () {
    test('takes the newest page of that conversation', () async {
      await caughtUp();
      repo.server.addAll([
        for (var i = 0; i < 40; i++) theirs(i),
        theirs(50, conversation: kNotice),
      ]);

      await sync.openConversation(kDm);

      expect(repo.calls, [
        (
          roomId: kRoom,
          conversation: kDm,
          before: null,
          after: null,
          limit: 30,
        ),
      ]);
      expect(await storedIds(), [for (var i = 10; i < 40; i++) idAt(i)]);
      expect((await store.edge(kDm)).reachedStart, isFalse);
      // Reading one conversation says nothing about the others.
      expect(await cursor(), isNull);
    });

    test('catches up first when the room is stale', () async {
      await syncedUpTo(0);
      repo.server.addAll([for (var i = 1; i <= 50; i++) theirs(i)]);

      await sync.openConversation(kDm);

      expect(repo.calls.map((c) => (c.after, c.conversation)), [
        (_startAt(0), null),
        (null, kDm),
      ]);
      expect(await stored(), hasLength(50));
      expect(await cursor(), idAt(50));
    });

    test('waits for the catch-up that is running', () async {
      final gate = Completer<void>();
      repo
        ..server.add(theirs(1))
        ..onList = (call) async {
          if (call == 1) await gate.future;
        };
      snapshot();
      await _settle();
      final opened = sync.openConversation(kDm);
      await _settle();
      expect(repo.calls, hasLength(1));

      gate.complete();
      await opened;
      expect(repo.calls.map((c) => c.conversation), [null, kDm]);
    });

    test('fails when the catch-up fails', () async {
      repo.onList = (_) async => throw _offline;

      await expectLater(sync.openConversation(kDm), throwsA(_offline));
      expect(repo.calls, hasLength(1));

      // The next try starts over.
      repo.onList = null;
      await sync.openConversation(kDm);
      expect(repo.calls.map((c) => c.conversation), [null, null, kDm]);
    });

    test('fails when its page fails and removes nothing', () async {
      await caughtUp();
      await store.upsert([theirs(1)]);
      repo.onList = (_) async => throw _offline;

      await expectLater(sync.openConversation(kDm), throwsA(_offline));
      expect(await storedIds(), [idAt(1)]);
    });

    test('reconciles that conversation within the page', () async {
      await caughtUp();
      repo.server.addAll([for (var i = 0; i < 40; i += 1) theirs(i)]);
      await store.upsert([
        theirs(5),
        theirs(20),
        theirs(45),
        mine(21),
        theirs(22, conversation: kNotice),
      ]);
      repo.server.removeWhere((m) => [5, 20, 21, 22].map(idAt).contains(m.id));

      await sync.openConversation(kDm);

      final ids = await storedIds();
      expect(ids, contains(idAt(5)), reason: 'before the page');
      expect(ids, contains(idAt(39)));
      expect(ids, isNot(contains(idAt(20))));
      expect(ids, isNot(contains(idAt(45))), reason: 'newest one withdrawn');
      expect(ids, contains(idAt(21)), reason: 'their own');
      expect(await storedIds(kNotice), [idAt(22)]);
    });

    test('a page that is the whole history reconciles all before it', () async {
      await caughtUp();
      await store.upsert([theirs(1), mine(2), theirs(7)]);
      repo.server.addAll([theirs(5), theirs(7)]);
      repo.undecodable.add(idAt(7));

      await sync.openConversation(kDm);

      expect(await storedIds(), [idAt(2), idAt(5), idAt(7)]);
      expect((await store.edge(kDm)).reachedStart, isTrue);

      repo.server.clear();
      await sync.openConversation(kDm);
      expect(await storedIds(), [idAt(2)]);
    });

    test('keeps what arrived while it was asking', () async {
      await caughtUp();
      repo.server.add(theirs(5));
      final gate = Completer<void>();
      repo.onList = (_) => gate.future;
      final opened = sync.openConversation(kDm);
      await _settle();

      live(theirs(4));
      live(theirs(6));
      await _settle();
      gate.complete();
      await opened;

      expect(await storedIds(), [idAt(4), idAt(5), idAt(6)]);
    });

    test('fails for a room that is not listed', () async {
      await expectLater(
        sync.openConversation(const NoticeConversation('r2')),
        throwsA(
          isA<AppFailure>().having((f) => f.code, 'code', 'ROOM_NOT_FOUND'),
        ),
      );
      expect(repo.calls, isEmpty);
    });
  });

  group('loadOlder', () {
    test('passes the oldest id and stops at the start', () async {
      await caughtUp();
      repo.server.addAll([for (var i = 0; i < 70; i++) theirs(i)]);
      await sync.openConversation(kDm);
      repo.calls.clear();

      expect(await sync.loadOlder(kDm), isTrue);
      expect(await sync.loadOlder(kDm), isFalse);
      expect(await stored(), hasLength(70));
      expect((await store.edge(kDm)).reachedStart, isTrue);
      expect(await sync.loadOlder(kDm), isFalse);

      expect(repo.calls, [
        for (final oldest in [40, 10])
          (
            roomId: kRoom,
            conversation: kDm,
            before: idAt(oldest),
            after: null,
            limit: 30,
          ),
      ]);
    });

    test('gets past a page it cannot decode', () async {
      await caughtUp();
      repo.server.addAll([for (var i = 0; i < 70; i++) theirs(i)]);
      await sync.openConversation(kDm);
      repo.undecodable.addAll([for (var i = 5; i < 40; i++) idAt(i)]);

      expect(await sync.loadOlder(kDm), isFalse);

      expect((await storedIds()).take(5), [
        for (var i = 0; i < 5; i++) idAt(i),
      ]);
    });

    test('waits for the running catch-up but does not start one', () async {
      await syncedUpTo(5);
      await store.upsert([theirs(5)]);
      repo.server.addAll([theirs(1), theirs(5), theirs(9)]);
      final gate = Completer<void>();
      repo.onList = (call) async {
        if (call == 1) await gate.future;
      };
      snapshot();
      await _settle();
      final older = sync.loadOlder(kDm);
      await _settle();
      expect(repo.calls, hasLength(1));
      gate.complete();
      expect(await older, isFalse);
      expect(repo.calls.last.before, idAt(5));

      signals.add(const RoomsStale(null));
      repo.calls.clear();
      await sync.loadOlder(const DmConversation(kRoom, 'else'));
      expect(repo.calls.map((c) => c.after), [null]);
    });

    test('throws AppFailure', () async {
      await caughtUp();
      repo.onList = (_) async => throw _offline;

      await expectLater(sync.loadOlder(kDm), throwsA(_offline));
    });
  });

  group('late translation or polish', () {
    const another = DmConversation(kRoom, 'another');

    /// [theirs] with the state the events are about.
    ChatMessage done(int minute) => theirs(
      minute,
      delivery: delivery(
        baseText: 'done',
        polish: PolishStatus.done,
        polishedText: 'polished',
      ),
    );

    ChatMessage pending(int minute) => theirs(
      minute,
      delivery: delivery(
        translation: TranslationStatus.pending,
        polish: PolishStatus.pending,
      ),
    );

    void event(ChatMessage m, [String t = 'message.polished']) =>
        frame(t, {'message': messageJson(m)});

    Future<ChatMessage?> one(int minute) async => [
      for (final m in await stored())
        if (m.id == idAt(minute)) m,
    ].firstOrNull;

    /// Caught up, with 300 to 399 of 400 messages here.
    Future<void> part() async {
      repo.server.addAll([for (var i = 0; i < 400; i++) pending(i)]);
      now = at(400);
      await caughtUp();
      expect((await storedIds()).first, idAt(300));
    }

    for (final t in ['message.translated', 'message.polished']) {
      test('$t from before the history here waits for its page', () async {
        await part();

        event(done(5), t);
        await _settle();
        expect((await storedIds()).first, idAt(300));

        while (await sync.loadOlder(kDm)) {}
        expect(await stored(), hasLength(400));
        expect((await one(5))!.delivery!.baseText, 'done');
        expect((await one(5))!.delivery!.polishedText, 'polished');
        expect((await one(6))!.delivery!.baseText, isNull);
      });
    }

    test('wins over a page that is on its way', () async {
      await part();
      final gate = Completer<void>();
      repo.onList = (_) => gate.future;
      final older = sync.loadOlder(kDm);
      await _settle();

      event(done(290));
      event(pending(290));
      gate.complete();
      await older;

      expect((await one(290))!.delivery!.polishedText, 'polished');
    });

    test('waits for the first sync', () async {
      repo
        ..server.addAll([pending(1), pending(2)])
        ..onList = (_) async => throw _offline;
      snapshot();
      await _settle();
      event(done(2));
      await _settle();
      expect(await stored(), isEmpty);

      repo.onList = null;
      snapshot();
      await _settle();
      expect(await storedIds(), [idAt(1), idAt(2)]);
      expect((await one(2))!.delivery!.polishedText, 'polished');
    });

    test('during a catch-up wins over its pages', () async {
      await syncedUpTo(5);
      repo.server.addAll([pending(3), pending(6)]);
      await store.upsert([
        theirs(4, delivery: delivery(translation: TranslationStatus.pending)),
      ]);
      repo.server.add(pending(4));
      final gate = Completer<void>();
      repo.onList = (_) => gate.future;
      snapshot();
      await _settle();
      event(done(4));
      event(done(6));
      await _settle();
      gate.complete();
      await _settle();

      expect((await one(4))!.delivery!.polishedText, 'polished');
      expect((await one(6))!.delivery!.polishedText, 'polished');
    });

    test('is stored when the room was empty at its first sync', () async {
      await caughtUp();
      event(done(1));
      await _settle();
      expect(await storedIds(), [idAt(1)]);
    });

    test('is stored when the history is complete', () async {
      repo.server.addAll([pending(5), pending(6)]);
      await caughtUp();
      await store.setReachedStart(kDm);

      event(done(1));
      await _settle();
      expect(await storedIds(), [idAt(1), idAt(5), idAt(6)]);
    });

    test('is stored inside the history', () async {
      repo.server.addAll([pending(5), pending(9)]);
      await caughtUp();

      event(done(7));
      await _settle();
      expect(await storedIds(), [idAt(5), idAt(7), idAt(9)]);
    });

    test(
      'in an empty conversation counts from 10 s before the cursor',
      () async {
        repo.server.add(pending(5));
        await caughtUp();
        ChatMessage at10(int milliseconds) {
          final t = at(5).subtract(Duration(milliseconds: milliseconds));
          return ChatMessage(
            id: '${uuidV7Floor(t).substring(0, 14)}7abc-8abc-0123456789ab',
            conversation: another,
            senderId: 'another',
            mine: false,
            kind: MessageKind.text,
            srcLang: 'ja',
            text: 'hi',
            polishRequested: false,
            createdAt: t,
            delivery: delivery(baseText: 'done'),
          );
        }

        event(at10(10001));
        await _settle();
        expect(await storedIds(another), isEmpty);

        event(at10(10000));
        await _settle();
        expect(await storedIds(another), [at10(10000).id]);
      },
    );

    test('updates a known message', () async {
      await part();

      event(done(300));
      event(done(350));
      await _settle();

      expect((await one(300))!.delivery!.polishedText, 'polished');
      expect((await one(350))!.delivery!.polishedText, 'polished');
    });

    test('updates a known message before the first sync too', () async {
      live(pending(2));
      event(done(2));
      await _settle();

      expect((await one(2))!.delivery!.polishedText, 'polished');
    });

    test('is dropped when its message is removed', () async {
      await part();
      event(done(5));
      frame('message.removed', {'message_id': idAt(5)});
      await _settle();

      while (await sync.loadOlder(kDm)) {}
      expect(await one(5), isNull);
      expect(await stored(), hasLength(399));
    });

    test('does not survive leaving the room', () async {
      await part();
      event(done(390 - 100));
      sync
        ..setRooms({})
        ..setRooms({kRoom});
      await caughtUp();
      while (await sync.loadOlder(kDm)) {}

      expect((await one(290))!.delivery!.polishedText, isNull);
    });

    test('never holds back a new message', () async {
      await part();

      live(theirs(5));
      await _settle();
      expect((await storedIds()).first, idAt(5));
    });
  });

  group('rooms', () {
    test('unlisted rooms are deleted and their catch-up is dropped', () async {
      sync.setRooms({kRoom, 'r2'});
      await store.upsert([theirs(1), theirs(2, conversation: _r2Dm)]);
      repo.server.addAll([theirs(1), theirs(3)]);
      final gate = Completer<void>();
      repo.onList = (_) => gate.future;
      snapshot();
      await _settle();

      sync.setRooms({'r2'});
      // Already on its way when the list arrived.
      live(theirs(4));
      gate.complete();
      await _settle();

      expect(await stored(), isEmpty);
      expect((await store.sync(kRoom)).synced, isFalse);
      expect(await storedIds(_r2Dm), [idAt(2)]);
      expect(repo.calls, hasLength(1));
    });

    test('a page opened before leaving is dropped without an error', () async {
      await caughtUp();
      repo.server.add(theirs(1));
      final gate = Completer<void>();
      repo.onList = (_) => gate.future;
      final opened = sync.openConversation(kDm);
      final older = sync.loadOlder(kDm);
      await _settle();

      sync.setRooms({});
      gate.completeError(_offline);
      await opened;
      expect(await older, isFalse);
      expect(await stored(), isEmpty);
    });

    test('leaving at any moment of opening leaves nothing behind', () async {
      for (var turns = 0; turns < 60; turns++) {
        sync.setRooms({kRoom});
        repo
          ..onList = null
          ..server.clear();
        await caughtUp();
        repo.server.add(theirs(1));
        final gate = Completer<void>();
        repo.onList = (_) => gate.future;
        final opened = sync.openConversation(kDm);
        await _settle();

        gate.complete();
        for (var i = 0; i < turns; i++) {
          await Future<void>.value();
        }
        sync.setRooms({});
        await opened;
        await _settle();

        expect(await store.edge(kDm), (
          oldest: null,
          reachedStart: false,
        ), reason: 'left after $turns turns');
      }
    });

    test('rejoined room syncs from scratch', () async {
      repo.server.addAll([theirs(1), theirs(2)]);
      await caughtUp();
      final gate = Completer<void>();
      repo.onList = (_) => gate.future;
      snapshot();
      await _settle();

      sync
        ..setRooms({})
        ..setRooms({kRoom});
      repo
        ..onList = null
        ..calls.clear();
      snapshot();
      await _settle();
      // The one from before leaving comes back late.
      gate.complete();
      await _settle();

      expect(repo.calls.single.after, isNull);
      final state = await store.sync(kRoom);
      expect(state.cursor, idAt(2));
      expect(state.baseline, idAt(2));
      expect(await storedIds(), [idAt(1), idAt(2)]);
    });
  });

  group('dispose', () {
    test('late page is dropped', () async {
      repo.server.addAll([for (var i = 0; i < 150; i++) theirs(i)]);
      await syncedUpTo(0);
      final gate = Completer<void>();
      repo.onList = (_) => gate.future;
      final done = sync.catchUp(kRoom);
      await _settle();

      sync.dispose();
      gate.complete();
      await done;
      await _settle();

      expect(repo.calls, hasLength(1));
      expect(await stored(), isEmpty);
      expect(await cursor(), idAt(0));
    });

    test('leaves no errors and no writes behind', () async {
      await caughtUp();
      final gate = Completer<void>();
      repo.onList = (_) => gate.future;
      snapshot();
      final opened = sync.openConversation(kDm);
      final older = sync.loadOlder(kDm);
      await _settle();

      sync
        ..dispose()
        ..dispose();
      gate.completeError(_offline);
      await opened;
      expect(await older, isFalse);

      live(theirs(1));
      snapshot();
      sync.setRooms({});
      await sync.catchUp(kRoom);
      await sync.openConversation(kDm);
      expect(await sync.loadOlder(kDm), isFalse);
      await _settle();
      expect(await stored(), isEmpty);
    });

    test('a closed database is no error either', () async {
      repo.server.add(theirs(1));
      final gate = Completer<void>();
      repo.onList = (_) => gate.future;
      snapshot();
      await _settle();

      await db.close();
      live(theirs(2));
      gate.complete();
      await _settle();
    });
  });

  group('chatSyncProvider', () {
    late MockRoomRepository rooms;
    late FakeSessionController session;
    late FakeWsClient client;
    late Future<List<Room>> Function() listMine;
    late Map<String, ChatDatabase> databases;

    Room room(String id) => Room(
      id: id,
      isOwner: false,
      status: RoomStatus.open,
      memberCount: 2,
      capacity: 5,
      members: const [],
    );

    ProviderContainer container() {
      session = FakeSessionController(
        const SessionReady(Me(id: kMe, onboarded: true)),
      );
      rooms = MockRoomRepository();
      when(() => rooms.listMine()).thenAnswer((_) => listMine());
      client = FakeWsClient();
      databases = {};
      // Never closes: tests look at the data after the session has ended.
      ChatStore storeOf(String userId) =>
          ChatStore(databases.putIfAbsent(userId, memoryDatabase));
      addTearDown(() async {
        for (final db in databases.values) {
          await db.close();
        }
      });
      return ProviderContainer.test(
        overrides: [
          sessionControllerProvider.overrideWith(() => session),
          roomRepositoryProvider.overrideWithValue(rooms),
          wsClientFactoryProvider.overrideWithValue(() => client),
          clockProvider.overrideWithValue(() => now),
          chatRepositoryProvider.overrideWithValue(repo),
          chatStoreProvider.overrideWith((ref) {
            final userId = ref.watch(readyUserIdProvider);
            return userId == null ? null : storeOf(userId);
          }),
        ],
      )..listen(chatSyncProvider, (_, _) {}, fireImmediately: true);
    }

    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      listMine = () async => [room(kRoom)];
    });

    test('follows the socket of the ready user', () async {
      repo.server.add(theirs(1));
      final c = container();
      await _settle();
      expect(c.read(chatSyncProvider), isNotNull);

      client
        ..moveTo(WsConnState.ready)
        ..push('room.snapshot', {
          'room_id': kRoom,
          'seq': 1,
          'room': {
            'id': kRoom,
            'status': 'open',
            'member_count': 2,
            'capacity': 5,
            'is_owner': false,
            'members': const <Object?>[],
          },
        });
      await _settle();
      client.push('message.new', {
        'room_id': kRoom,
        'message': messageJson(theirs(2)),
      });
      await _settle();

      final store = ChatStore(databases[kMe]!);
      expect((await store.sync(kRoom)).cursor, idAt(2));

      session.current = const SessionUnauthenticated();
      expect(c.read(chatSyncProvider), isNull);
    });

    test('knows a new room before its snapshot arrives', () async {
      final c = container();
      await _settle();
      client.moveTo(WsConnState.ready);

      listMine = () async => [room(kRoom), room('r2')];
      await c.read(roomsProvider.notifier).refresh();
      client.push('room.snapshot', {
        'room_id': 'r2',
        'seq': 1,
        'room': const <String, Object?>{},
      });
      await _settle();

      expect(repo.calls.map((call) => call.roomId), ['r2']);
    });

    test('keeps only listed rooms, once the list is known', () async {
      final loading = Completer<List<Room>>();
      listMine = () => loading.future;
      final c = container();
      final store = ChatStore(databases[kMe]!);
      await store.upsert([theirs(1), theirs(2, conversation: _r2Dm)]);
      await _settle();
      expect(await store.newestId('r2'), idAt(2));

      loading.complete([room(kRoom)]);
      await _settle();
      expect(await store.newestId('r2'), isNull);
      expect(await store.newestId(kRoom), idAt(1));
      expect(c.read(roomsProvider).hasValue, isTrue);
    });

    test('a list that failed to load deletes nothing', () async {
      listMine = () async => throw _offline;
      container();
      final store = ChatStore(databases[kMe]!);
      await store.upsert([theirs(1)]);
      await _settle();

      expect(await store.newestId(kRoom), idAt(1));
    });

    test('the end of the session deletes nothing', () async {
      final c = container();
      await _settle();
      final store = ChatStore(databases[kMe]!);
      await store.upsert([theirs(1)]);

      session.current = const SessionUnauthenticated();
      // The list empties before anything else notices.
      expect(await c.read(roomsProvider.future), isEmpty);
      await _settle();

      expect(await store.newestId(kRoom), idAt(1));
    });

    testWidgets('nor while the providers wait for a frame', (tester) async {
      final recorder = _MockStore();
      when(() => recorder.keepRooms(any())).thenAnswer((_) async {});
      session = FakeSessionController(
        const SessionReady(Me(id: kMe, onboarded: true)),
      );
      rooms = MockRoomRepository();
      when(() => rooms.listMine()).thenAnswer((_) => listMine());
      final c = ProviderContainer.test(
        overrides: [
          sessionControllerProvider.overrideWith(() => session),
          roomRepositoryProvider.overrideWithValue(rooms),
          wsClientProvider.overrideWithValue(null),
          chatRepositoryProvider.overrideWithValue(repo),
          chatStoreProvider.overrideWithValue(recorder),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: Consumer(
            builder: (context, ref, _) {
              ref.watch(chatSyncProvider);
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pump();
      verify(() => recorder.keepRooms({kRoom})).called(1);

      session.current = const SessionUnauthenticated();
      c.read(roomsProvider);
      await tester.idle();
      expect(c.read(roomsProvider).value, isEmpty);
      verifyNever(() => recorder.keepRooms(any()));
      await tester.pump(const Duration(seconds: 1));
    });

    test("another user's list deletes nothing", () async {
      final c = container();
      await _settle();
      final late = Completer<List<Room>>();
      listMine = () => late.future;
      final refresh = c.read(roomsProvider.notifier).refresh();

      listMine = () async => [room('r2')];
      session.current = const SessionReady(Me(id: kPeer, onboarded: true));
      c.read(chatSyncProvider);
      await _settle();
      final store = ChatStore(databases[kPeer]!);
      await store.upsert([theirs(2, conversation: _r2Dm)]);

      late.complete([room(kRoom)]);
      await refresh;
      await _settle();

      expect(await store.newestId('r2'), idAt(2));
      expect(c.read(roomsProvider).value!.single.id, 'r2');
    });
  });
}

class _MockStore extends Mock implements ChatStore;

const _r2Dm = DmConversation('r2', kPeer);

/// Says there is more but never gets anywhere.
class _StuckRepository extends _FakeRepository {
  @override
  Future<ChatPage> list(
    String roomId, {
    Conversation? conversation,
    String? before,
    String? after,
    int limit = 30,
  }) async {
    await super.list(roomId, after: after, limit: limit);
    return ChatPage(items: [theirs(1)], hasMore: true);
  }
}
