import 'dart:async';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/core/analytics/analytics.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/chat_sender.dart';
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
import 'chat_fixtures.dart';

/// The server's copy of [item], the [n]th message.
ChatMessage _accepted(OutboxItem item, int n, {bool? polishRequested}) =>
    ChatMessage(
      id: idAt(n),
      conversation: item.conversation,
      senderId: kMe,
      mine: true,
      kind: item.kind,
      phraseId: item.phraseId,
      srcLang: 'en',
      text: item.text!,
      clientMsgId: item.clientMsgId,
      polishRequested: polishRequested ?? item.polish,
      createdAt: at(n),
    );

/// Accepts everything unless [onSend] says otherwise.
class _FakeRepository implements ChatRepository {
  final sent = <OutboxItem>[];

  List<String?> get sentTexts => [for (final item in sent) item.text];

  List<String> get sentIds => [for (final item in sent) item.clientMsgId];

  Future<ChatMessage> Function(OutboxItem item)? onSend;

  void failWith(String code, {Map<String, Object?> details = const {}}) =>
      onSend = (_) async => throw AppFailure(code, details: details);

  @override
  Future<ChatMessage> send(OutboxItem item) async {
    sent.add(item);
    final n = sent.length;
    return await onSend?.call(item) ?? _accepted(item, n);
  }

  @override
  Future<ChatPage> list(
    String roomId, {
    Conversation? conversation,
    String? before,
    String? after,
    int limit = 30,
  }) => throw UnimplementedError();

  @override
  Future<ChatMessage> polish(String deliveryId) => throw UnimplementedError();

  @override
  Future<PhraseBook?> phrases(String version) => throw UnimplementedError();

  @override
  ChatMessage? decode(Map<String, Object?> json) => null;
}

Future<void> _settle() => pumpEventQueue(times: 200);

class _TestStore extends ChatStore {
  new(super._db);

  /// How many times storing a message fails.
  int failures = 0;

  /// Called when an outbox item has been updated.
  void Function(OutboxItem item)? onUpdated;

  /// Called just before an outbox item is updated.
  void Function(OutboxItem item)? beforeUpdate;

  /// If set, the next [outbox] reads at once, but answers only when the gate
  /// is open: a list that is old by then.
  Completer<void>? holdOutbox;

  @override
  Future<void> updateOutbox(OutboxItem item) async {
    beforeUpdate?.call(item);
    await super.updateOutbox(item);
    onUpdated?.call(item);
  }

  @override
  Future<List<OutboxItem>> outbox() async {
    final items = await super.outbox();
    final gate = holdOutbox;
    holdOutbox = null;
    if (gate != null) await gate.future;
    return items;
  }

  @override
  Future<void> upsert(Iterable<ChatMessage> messages) => failures-- > 0
      ? Future.error(StateError('full'))
      : super.upsert(messages);
}

const _offline = AppFailure(AppFailure.network);
const _broken = AppFailure(AppFailure.unknown);
const _r2Dm = DmConversation('r2', kPeer);

void main() {
  late ChatDatabase db;
  late ChatStore store;
  late _FakeRepository repo;
  late ChatSender sender;
  late List<SendNotice> notices;
  late int roomsRefreshed;
  late List<OutboxItem> sentOk;

  var now = at(60);
  late StreamController<ChatSignal> signals;

  ChatSender make() {
    final made = ChatSender(
      store: store,
      repository: repo,
      clock: () => now,
      onRoomNotFound: () => roomsRefreshed++,
      onSent: sentOk.add,
      signals: signals.stream,
    );
    made.notices.listen(notices.add);
    return made;
  }

  setUp(() {
    now = at(60);
    signals = StreamController<ChatSignal>.broadcast();
    db = memoryDatabase();
    store = ChatStore(db);
    repo = _FakeRepository();
    notices = [];
    roomsRefreshed = 0;
    sentOk = [];
    sender = make();
  });

  tearDown(() async {
    sender.dispose();
    await signals.close();
    await db.close();
  });

  /// Each line of [c] as `sent <text>` or `<state> <text>`.
  Future<List<String>> lines([Conversation c = kDm]) async => [
    for (final entry in await store.watch(c).first)
      switch (entry) {
        SentEntry(:final message) => 'sent ${message.text}',
        UnsentEntry(:final item) => '${item.state.name} ${item.text}',
      },
  ];

  Future<OutboxItem> only() async => (await store.outbox()).single;

  /// Sends a text that fails with the error, and returns its item.
  Future<OutboxItem> failed(
    String code, {
    Map<String, Object?> details = const {},
  }) async {
    repo.failWith(code, details: details);
    await sender.sendText(kDm, 'hello');
    await _settle();
    return await only();
  }

  group('message_sent', () {
    test('a sent message is reported once, with what it was', () async {
      await sender.sendText(kDm, 'hello', polish: true);
      await sender.sendPhrase(kNotice, 'p1', 'Good night');
      await _settle();

      expect(sentOk.map(messageSentEvent), [
        AnalyticsEvent.messageSent(kind: 'dm', polished: true, phrase: false),
        AnalyticsEvent.messageSent(
          kind: 'notice',
          polished: false,
          phrase: true,
        ),
      ]);
    });

    test('a failing hook does not lose the sent message', () async {
      sender.dispose();
      sender = ChatSender(
        store: store,
        repository: repo,
        clock: () => now,
        onRoomNotFound: () {},
        onSent: (_) => throw StateError('disposed ref'),
        signals: signals.stream,
      );
      await sender.sendText(kDm, 'hello');
      await _settle();

      expect(await lines(), ['sent hello']);
    });

    test('a blocked or failed message is not reported', () async {
      await failed('CONTENT_BLOCKED');
      repo.onSend = (_) async => throw _broken;
      await sender.sendText(kDm, 'again');
      await _settle();

      expect(sentOk, isEmpty);
    });

    test('offline, then sent later: reported once', () async {
      var online = false;
      repo.onSend = (item) async =>
          online ? _accepted(item, repo.sent.length) : throw _offline;
      await sender.sendText(kDm, 'a');
      await _settle();
      expect(sentOk, isEmpty);

      online = true;
      await sender.flush();
      await _settle();
      await sender.flush();
      await _settle();

      expect(sentOk, hasLength(1));
    });
  });

  group('sending', () {
    test('item is stored before the request goes out', () async {
      OutboxItem? atRequest;
      repo.onSend = (item) async {
        atRequest = await only();
        return _accepted(item, 1);
      };

      await sender.sendText(kDm, 'hello');
      await _settle();

      final stored = atRequest!;
      expect(stored.clientMsgId, matches(RegExp(r'^[0-9a-f]{32}$')));
      expect(stored.clientMsgId, repo.sent.single.clientMsgId);
      expect(stored.conversation, kDm);
      expect(stored.kind, MessageKind.text);
      expect(stored.text, 'hello');
      expect(stored.polish, isFalse);
      expect(stored.createdAt, at(60));
      expect(stored.state, OutboxState.sending);
    });

    test('success replaces the pending entry', () async {
      final gate = Completer<void>();
      repo.onSend = (item) async {
        await gate.future;
        return _accepted(item, 1);
      };
      await sender.sendText(kDm, 'hello');
      await _settle();
      expect(await lines(), ['sending hello']);

      gate.complete();
      await _settle();

      expect(await lines(), ['sent hello']);
      expect(await store.outbox(), isEmpty);
      expect(notices, isEmpty);
    });

    test('a phrase is sent by its id and kept with its text', () async {
      repo.onSend = (_) async => throw _broken;
      await sender.sendPhrase(kNotice, 'p1', 'Good night');
      await _settle();

      final stored = await only();
      expect(stored.conversation, kNotice);
      expect(stored.kind, MessageKind.phrase);
      expect(stored.phraseId, 'p1');
      expect(stored.text, 'Good night');
      expect(stored.polish, isFalse);
      expect(repo.sent.single.phraseId, 'p1');

      repo.onSend = null;
      await sender.retry(stored.clientMsgId);
      await _settle();
      expect(repo.sent.last.kind, MessageKind.phrase);
      expect(repo.sent.last.phraseId, 'p1');
      expect(await lines(kNotice), ['sent Good night']);
    });

    test('every message gets an id of its own', () async {
      await sender.sendText(kDm, 'hello');
      await sender.sendText(kDm, 'hello');
      await _settle();

      expect({for (final item in repo.sent) item.clientMsgId}, hasLength(2));
    });

    test('text is trimmed, empty and over 500 runes are refused', () async {
      await sender.sendText(kDm, '');
      await sender.sendText(kDm, ' \n\t ');
      await sender.sendText(kDm, '\u{1F600}' * 501);
      await _settle();
      expect(repo.sent, isEmpty);
      expect(await store.outbox(), isEmpty);

      await sender.sendText(kDm, '  hi\nthere \n');
      // 1000 UTF-16 units.
      await sender.sendText(kDm, ' ${'\u{1F600}' * 500} ');
      await _settle();
      expect(repo.sentTexts, ['hi\nthere', '\u{1F600}' * 500]);
    });

    test('a message that cannot be stored is not sent', () async {
      final broken = ChatDatabase(
        DatabaseConnection(
          NativeDatabase.memory(setup: (_) => throw StateError('broken')),
        ),
      );
      store = ChatStore(broken);
      final stuck = make();

      await expectLater(
        stuck.sendText(kDm, 'hello'),
        throwsA(isA<AppFailure>()),
      );
      await stuck.retry('c1');
      await stuck.discard('c1');
      await _settle();

      expect(repo.sent, isEmpty);
      stuck.dispose();
      broken.close().ignore();
    });
  });

  test('an answer that cannot be stored leaves the item to retry', () async {
    final flaky = _TestStore(db)..failures = 1;
    store = flaky;
    sender.dispose();
    sender = make();

    await sender.sendText(kDm, 'a');
    await sender.sendText(kDm, 'b');
    await _settle();

    expect(await lines(), ['sent b', 'failed a']);
    final item = await only();
    expect(canRetry(item), isTrue);
    await sender.retry(item.clientMsgId);
    await _settle();
    expect(repo.sent.last.clientMsgId, item.clientMsgId);
    expect(await store.outbox(), isEmpty);
  });

  group('the queue', () {
    test('one request at a time per conversation, in order', () async {
      final gates = <Completer<void>>[];
      repo.onSend = (item) async {
        final gate = Completer<void>();
        gates.add(gate);
        final n = gates.length;
        await gate.future;
        return _accepted(item, n);
      };
      for (final text in ['a', 'b', 'c']) {
        unawaited(sender.sendText(kDm, text));
      }
      await _settle();
      expect(await lines(), ['sending a', 'queued b', 'queued c']);

      for (var i = 0; i < 3; i++) {
        expect(gates, hasLength(i + 1));
        gates[i].complete();
        await _settle();
      }

      expect(repo.sentTexts, ['a', 'b', 'c']);
      expect(await lines(), ['sent a', 'sent b', 'sent c']);

      // And again after it has run empty.
      unawaited(sender.sendText(kDm, 'd'));
      await _settle();
      expect(repo.sentTexts.last, 'd');
      gates.last.complete();
      await _settle();
    });

    test('a failed item does not hold up the next', () async {
      repo.onSend = (item) async =>
          item.text == 'a' ? throw _broken : _accepted(item, 2);

      await sender.sendText(kDm, 'a');
      await sender.sendText(kDm, 'b');
      await _settle();

      expect(await lines(), ['sent b', 'failed a']);
    });

    test('conversations send independently', () async {
      final gate = Completer<void>();
      repo.onSend = (item) async {
        final n = repo.sent.length;
        if (item.conversation == kDm) await gate.future;
        return _accepted(item, n);
      };

      await sender.sendText(kDm, 'a');
      await sender.sendText(kNotice, 'b');
      // The same peer in another room.
      await sender.sendText(_r2Dm, 'c');
      await _settle();

      expect(await lines(), ['sending a']);
      expect(await lines(kNotice), ['sent b']);
      expect(await lines(_r2Dm), ['sent c']);
      gate.complete();
      await _settle();
      expect(await lines(), ['sent a']);
    });

    test('what is gone by its turn is not sent', () async {
      final gate = Completer<void>();
      repo.onSend = (item) async {
        final n = repo.sent.length;
        await gate.future;
        return _accepted(item, n);
      };
      for (final text in ['a', 'b', 'c', 'd']) {
        await sender.sendText(kDm, text);
      }
      await _settle();
      final items = await store.outbox();

      await sender.discard(items[1].clientMsgId);
      // E.g. with a room the user has left.
      await store.removeOutbox(items[2].clientMsgId);
      gate.complete();
      await _settle();

      expect(repo.sentTexts, ['a', 'd']);
      expect(await lines(), ['sent a', 'sent d']);
    });
  });

  group('failing', () {
    test('a failure that is not transient marks failed', () async {
      final item = await failed(AppFailure.unknown);

      expect(item.state, OutboxState.failed);
      expect(item.errorCode, 'UNKNOWN');
      expect(item.errorReason, isNull);
      expect(item.attempts, 0);
      expect(canRetry(item), isTrue);
      expect(notices, isEmpty);
      expect(roomsRefreshed, 0);
    });

    test('anything else thrown is an unknown failure', () async {
      repo.onSend = (_) async => throw StateError('bug');
      await sender.sendText(kDm, 'hello');
      await _settle();

      final item = await only();
      expect(item.state, OutboxState.failed);
      expect(item.errorCode, AppFailure.unknown);
      expect(canRetry(item), isTrue);
    });

    test('the end of the session keeps the item for the next login', () async {
      final item = await failed(AppFailure.unauthorized);

      expect(item.state, OutboxState.queued);
      expect(item.attempts, 0);
      expect(item.errorCode, isNull);
    });

    test('CONTENT_BLOCKED marks blocked', () async {
      final item = await failed('CONTENT_BLOCKED');

      expect(item.state, OutboxState.blocked);
      expect(canRetry(item), isFalse);
      await sender.retry(item.clientMsgId);
      await _settle();
      expect(repo.sent, hasLength(1));
      expect((await only()).state, OutboxState.blocked);
    });

    for (final code in ['AGE_RESTRICTED', 'VALIDATION_FAILED']) {
      test('$code cannot be retried', () async {
        final item = await failed(code);

        expect(item.state, OutboxState.failed);
        expect(item.errorCode, code);
        expect(canRetry(item), isFalse);
        await sender.retry(item.clientMsgId);
        await _settle();
        expect(repo.sent, hasLength(1));
        expect((await only()).errorCode, code);
        expect(roomsRefreshed, 0);
      });
    }

    test('only failed items can be retried', () {
      expect(
        [
          for (final state in OutboxState.values)
            if (canRetry(unsent('c1', state: state, errorCode: 'NETWORK')))
              state,
        ],
        [OutboxState.failed],
      );
    });

    test(
      'RATE_LIMITED emits rateLimited, notice_daily emits noticeDaily',
      () async {
        var item = await failed('RATE_LIMITED');
        expect(item.state, OutboxState.failed);
        expect(item.errorReason, isNull);
        expect(canRetry(item), isTrue);
        expect(notices, [SendNotice.rateLimited]);

        await sender.discard(item.clientMsgId);
        notices.clear();
        item = await failed(
          'RATE_LIMITED',
          details: {'reason': 'notice_daily'},
        );
        expect(item.state, OutboxState.failed);
        expect(item.errorCode, 'RATE_LIMITED');
        expect(item.errorReason, 'notice_daily');
        expect(canRetry(item), isTrue);
        expect(notices, [SendNotice.noticeDaily]);
      },
    );

    test('reply_daily emits replyDaily; a gone notice is final', () async {
      var item = await failed(
        'RATE_LIMITED',
        details: {'reason': 'reply_daily'},
      );
      expect(notices, [SendNotice.replyDaily]);
      expect(canRetry(item), isTrue);

      await sender.discard(item.clientMsgId);
      item = await failed('MESSAGE_NOT_FOUND');
      expect(item.state, OutboxState.failed);
      expect(canRetry(item), isFalse);
    });

    test('a reason that is not text is ignored', () async {
      final item = await failed('RATE_LIMITED', details: {'reason': 1});

      expect(item.errorCode, 'RATE_LIMITED');
      expect(item.errorReason, isNull);
      expect(notices, [SendNotice.rateLimited]);
    });

    test('ROOM_NOT_FOUND refreshes rooms', () async {
      final item = await failed('ROOM_NOT_FOUND');

      expect(roomsRefreshed, 1);
      expect(item.state, OutboxState.failed);
      expect(item.errorCode, 'ROOM_NOT_FOUND');
      expect(canRetry(item), isFalse);
      await sender.retry(item.clientMsgId);
      await _settle();
      expect(repo.sent, hasLength(1));
    });
  });

  group('polish', () {
    test('polish asked but refused emits polishUsedUp', () async {
      repo.onSend = (item) async => _accepted(item, 1, polishRequested: false);

      await sender.sendText(kDm, 'hello', polish: true);
      await _settle();

      expect(repo.sent.single.polish, isTrue);
      expect(await lines(), ['sent hello']);
      expect(notices, [SendNotice.polishUsedUp]);
    });

    test('granted, or not asked for, emits nothing', () async {
      await sender.sendText(kDm, 'a', polish: true);
      await sender.sendText(kDm, 'b');
      await sender.sendPhrase(kDm, 'p1', 'c');
      await _settle();

      expect(repo.sent, hasLength(3));
      expect(notices, isEmpty);
    });

    test('a refusal is told even if the echo came first', () async {
      repo.onSend = (item) async {
        final message = _accepted(item, 1, polishRequested: false);
        await store.upsert([message]);
        return message;
      };

      await sender.sendText(kDm, 'hello', polish: true);
      await _settle();

      expect(await lines(), ['sent hello']);
      expect(notices, [SendNotice.polishUsedUp]);
    });
  });

  group('retry', () {
    test('retry reuses client_msg_id', () async {
      final item = await failed(AppFailure.unknown);
      repo.onSend = null;

      await sender.retry(item.clientMsgId);
      await _settle();

      expect(repo.sent, hasLength(2));
      expect(repo.sent[1].clientMsgId, item.clientMsgId);
      expect(repo.sent[1].text, 'hello');
      expect(await lines(), ['sent hello']);
    });

    test('goes to the end of the queue and forgets the error', () async {
      final item = await failed(
        'RATE_LIMITED',
        details: {'reason': 'notice_daily'},
      );
      final gate = Completer<void>();
      repo.onSend = (item) async {
        final n = repo.sent.length;
        await gate.future;
        return _accepted(item, n);
      };
      await sender.sendText(kDm, 'b');
      await sender.sendText(kDm, 'c');

      await sender.retry(item.clientMsgId);
      await _settle();
      final waiting = (await store.outboxItem(item.clientMsgId))!;
      expect(waiting.state, OutboxState.queued);
      expect(waiting.errorCode, isNull);
      expect(waiting.errorReason, isNull);

      gate.complete();
      await _settle();
      expect(repo.sentTexts, ['hello', 'b', 'c', 'hello']);
      expect(await store.outbox(), isEmpty);
    });

    test('twice sends once', () async {
      final item = await failed(AppFailure.unknown);
      final gate = Completer<void>();
      repo.onSend = (_) async {
        await gate.future;
        throw _broken;
      };

      unawaited(sender.retry(item.clientMsgId));
      unawaited(sender.retry(item.clientMsgId));
      await _settle();
      expect(await lines(), ['sending hello']);
      // Nor while it is being sent.
      await sender.retry(item.clientMsgId);
      gate.complete();
      await _settle();

      expect(repo.sent, hasLength(2));
      expect(await lines(), ['failed hello']);
      // But again once it has failed again.
      await sender.retry(item.clientMsgId);
      await _settle();
      expect(repo.sent, hasLength(3));
    });

    test('works as soon as the failure shows', () async {
      final hooked = _TestStore(db);
      store = hooked;
      sender.dispose();
      sender = make();
      var retried = false;
      hooked.onUpdated = (item) {
        if (item.state != OutboxState.failed || retried) return;
        retried = true;
        repo.onSend = null;
        unawaited(sender.retry(item.clientMsgId));
      };
      repo.onSend = (_) async => throw _broken;

      await sender.sendText(kDm, 'a');
      await _settle();

      expect(repo.sent, hasLength(2));
      expect(await lines(), ['sent a']);
    });

    test('of something unknown does nothing', () async {
      await sender.retry('nothing');
      await _settle();

      expect(repo.sent, isEmpty);
      expect(await store.outbox(), isEmpty);
    });
  });

  group('offline', () {
    /// Fails with [_offline] until [online] is set.
    var online = false;
    setUp(() async {
      // The start of the sender is over.
      await _settle();
      online = false;
      repo.onSend = (item) async =>
          online ? _accepted(item, repo.sent.length) : throw _offline;
    });

    /// [n] items for one conversation, queued without being tried.
    Future<void> queue(int n) async {
      for (var i = 1; i <= n; i++) {
        await store.addOutbox(unsent('c$i', minute: i));
      }
    }

    /// The store with hooks, for the sender.
    Future<_TestStore> hook() async {
      final hooked = _TestStore(db);
      store = hooked;
      sender.dispose();
      sender = make();
      await _settle();
      return hooked;
    }

    /// A room sync, as the coordinator signals it.
    Future<void> synced([String roomId = kRoom]) async {
      signals.add(RoomSynced(roomId));
      await _settle();
    }

    test('transient failure stays queued', () async {
      await sender.sendText(kDm, 'a');
      await _settle();

      final item = await only();
      expect(item.state, OutboxState.queued);
      expect(item.attempts, 1);
      expect(item.errorCode, isNull);
      expect(repo.sent, hasLength(1));
      expect(notices, isEmpty);
      // The bubble says waiting, not failed.
      expect(await lines(), ['queued a']);
    });

    for (final failure in [
      const AppFailure('NOT_READY', status: 503),
      const AppFailure(AppFailure.unknown, status: 500),
      const AppFailure(AppFailure.unknown, status: 502),
    ]) {
      test('$failure is transient too', () async {
        repo.onSend = (_) async => throw failure;
        await sender.sendText(kDm, 'a');
        await _settle();
        expect((await only()).state, OutboxState.queued);
      });
    }

    test('what is not transient', () {
      expect(isTransient(const AppFailure('X', status: 429)), isFalse);
      expect(isTransient(const AppFailure('X')), isFalse);
      expect(isTransient(const AppFailure(AppFailure.network)), isTrue);
    });

    test('third transient failure marks failed', () async {
      await sender.sendText(kDm, 'a');
      await _settle();
      await synced();
      expect((await only()).attempts, 2);
      expect((await only()).state, OutboxState.queued);
      await synced();

      final item = await only();
      expect(item.state, OutboxState.failed);
      expect(item.errorCode, 'NETWORK');
      expect(item.attempts, 3);
      expect(canRetry(item), isTrue);
      // And nothing sends it by itself any more.
      await synced();
      expect(repo.sent, hasLength(3));
    });

    test('manual retry resets attempts', () async {
      await sender.sendText(kDm, 'a');
      await _settle();
      await synced();
      await synced();
      final id = (await only()).clientMsgId;
      expect((await only()).state, OutboxState.failed);

      await sender.retry(id);
      await _settle();

      // Offline again: waiting, one attempt, not failed.
      final item = await only();
      expect(item.state, OutboxState.queued);
      expect(item.attempts, 1);
      expect(repo.sent, hasLength(4));
    });

    test('flush sends in order with the same client_msg_id', () async {
      await queue(3);
      await sender.flush();
      await _settle();
      // Only the first is tried; the others keep their place.
      expect(repo.sentIds, ['c1']);

      online = true;
      await synced();

      expect(repo.sentIds, ['c1', 'c1', 'c2', 'c3']);
      expect(await store.outbox(), isEmpty);
    });

    test('only the room that synced is flushed', () async {
      await store.addOutbox(unsent('c1'));
      await store.addOutbox(unsent('c2', conversation: _r2Dm, minute: 1));
      await sender.flush();
      await _settle();
      expect(repo.sentIds, ['c1', 'c2']);

      online = true;
      await synced();
      expect(repo.sentIds, ['c1', 'c2', 'c1']);
      // Of r2 nothing went out.
      expect((await only()).clientMsgId, 'c2');

      await synced('r2');
      expect(repo.sentIds, ['c1', 'c2', 'c1', 'c2']);
    });

    test('other signals do not flush', () async {
      await sender.sendText(kDm, 'a');
      await _settle();
      online = true;
      signals.add(const RoomsStale(null));
      await _settle();
      expect(repo.sent, hasLength(1));
    });

    test('queued over 24 h becomes failed and is not sent', () async {
      await sender.sendText(kDm, 'a');
      await _settle();
      now = at(60 + 24 * 60 + 1);
      online = true;

      await synced();

      final item = await only();
      expect(item.state, OutboxState.failed);
      expect(item.errorCode, 'NETWORK');
      expect(item.errorReason, 'expired');
      expect(repo.sent, hasLength(1));
      expect(canRetry(item), isTrue);
    });

    test('exactly 24 h still goes out', () async {
      await sender.sendText(kDm, 'a');
      await _settle();
      now = at(60 + 24 * 60);
      online = true;
      await sender.flush();
      await _settle();
      expect(await lines(), ['sent a']);
    });

    test('manual retry still works after 24 h', () async {
      await sender.sendText(kDm, 'a');
      await _settle();
      now = at(60 + 24 * 60 + 1);
      await sender.flush();
      await _settle();
      expect((await only()).errorReason, 'expired');

      online = true;
      await sender.retry((await only()).clientMsgId);
      await _settle();

      expect(await lines(), ['sent a']);
    });

    test('expired at start', () async {
      await store.addOutbox(unsent('c1'));
      sender.dispose();
      now = at(24 * 60 + 1);
      sender = make();
      await _settle();

      expect(repo.sent, isEmpty);
      expect((await only()).errorReason, 'expired');
    });

    test('non-transient failure is never resent automatically', () async {
      repo.failWith('RATE_LIMITED');
      await sender.sendText(kDm, 'a');
      await _settle();
      repo.onSend = null;
      await synced();
      await sender.flush();
      await _settle();

      expect(repo.sent, hasLength(1));
      expect((await only()).state, OutboxState.failed);
    });

    test('blocked items are never resent automatically', () async {
      repo.failWith('CONTENT_BLOCKED');
      await sender.sendText(kDm, 'a');
      await _settle();
      repo.onSend = null;
      await sender.flush();
      await _settle();
      expect(repo.sent, hasLength(1));
      expect((await only()).state, OutboxState.blocked);
    });

    test('concurrent flushes do not double send', () async {
      await queue(2);
      final gate = Completer<void>();
      repo.onSend = (item) async {
        await gate.future;
        return _accepted(item, repo.sent.length);
      };

      signals.add(const RoomSynced(kRoom));
      unawaited(sender.flush());
      unawaited(sender.flush());
      await _settle();
      // c1 is on its way, c2 waits for it.
      expect(repo.sentIds, ['c1']);
      await sender.flush();
      await _settle();
      expect(repo.sentIds, ['c1']);

      gate.complete();
      await _settle();
      expect(repo.sentIds, ['c1', 'c2']);
      expect(await store.outbox(), isEmpty);
    });

    test('a list that is old by now does not send what moved on', () async {
      final hooked = await hook();
      await store.addOutbox(unsent('c1'));
      final gate = Completer<void>();
      repo.onSend = (_) async {
        await gate.future;
        throw _broken;
      };

      // F1 has read c1 as queued, but is slow.
      final old = Completer<void>();
      hooked.holdOutbox = old;
      unawaited(sender.flush());
      await _settle();
      // c1 goes out, and F1's list is not the truth any more.
      await synced();
      expect(repo.sentIds, ['c1']);
      old.complete();
      await _settle();
      gate.complete();
      await _settle();

      expect(repo.sentIds, ['c1']);
      expect((await only()).state, OutboxState.failed);
    });

    test('a list that is old by now does not bypass a stall', () async {
      final hooked = await hook();
      await queue(1);
      await sender.flush();
      await _settle();
      expect(repo.sentIds, ['c1']);

      final old = Completer<void>();
      hooked.holdOutbox = old;
      unawaited(sender.flush());
      await _settle();
      // A fresh trigger: c1 is tried again and fails again.
      await synced();
      expect(repo.sentIds, ['c1', 'c1']);
      old.complete();
      await _settle();

      // The old list would have been a third attempt, too early.
      expect(repo.sentIds, ['c1', 'c1']);
      final item = await only();
      expect(item.state, OutboxState.queued);
      expect(item.attempts, 2);
    });

    test('a trigger while a request is failing is not lost', () async {
      final hooked = await hook();
      await store.addOutbox(unsent('c1'));
      var fired = false;
      hooked.beforeUpdate = (item) {
        if (item.state != OutboxState.queued || fired) return;
        fired = true;
        // The connection is back before the failure has been stored.
        online = true;
        signals.add(const RoomSynced(kRoom));
      };

      await sender.flush();
      await _settle();

      expect(repo.sentIds, ['c1', 'c1']);
      expect(await store.outbox(), isEmpty);
    });

    test('a written message is a trigger and goes behind older ones', () async {
      await queue(1);
      await sender.flush();
      await _settle();
      expect(repo.sentIds, ['c1']);

      online = true;
      await sender.sendText(kDm, 'b');
      await _settle();

      expect(repo.sentTexts, ['hello', 'hello', 'b']);
      expect(repo.sentIds.take(2), ['c1', 'c1']);
      expect(await store.outbox(), isEmpty);
    });

    test('a message written while offline keeps its place', () async {
      await queue(1);
      await sender.flush();
      await _settle();

      await sender.sendText(kDm, 'b');
      await _settle();
      // c1 is tried again, and b is not tried before it.
      expect(repo.sentIds, ['c1', 'c1']);
      expect(await lines(), ['queued hello', 'queued b']);
      expect([for (final i in await store.outbox()) i.attempts], [1, 0]);

      online = true;
      await synced();
      expect(repo.sentTexts, ['hello', 'hello', 'hello', 'b']);
      expect(await store.outbox(), isEmpty);
    });

    test('sends made offline do not use up the oldest one', () async {
      for (var i = 1; i <= 5; i++) {
        await sender.sendText(kDm, 't$i');
        await _settle();
      }

      final items = await store.outbox();
      expect(items, hasLength(5));
      expect(items.every((i) => i.state == OutboxState.queued), isTrue);
      expect(items.first.attempts, 1);
      expect([for (final i in items.skip(1)) i.attempts], everyElement(0));

      online = true;
      repo.sent.clear();
      await synced();
      expect(repo.sentTexts, ['t1', 't2', 't3', 't4', 't5']);
      expect(await store.outbox(), isEmpty);
    });

    test('a failing conversation does not make another send again', () async {
      await sender.sendText(kDm, 'a');
      await sender.sendText(_r2Dm, 'x');
      await _settle();
      expect(repo.sentTexts, ['a', 'x']);

      await sender.sendText(kDm, 'b');
      await _settle();

      // Only the conversation written to tries its oldest again.
      expect(repo.sentTexts, ['a', 'x', 'a']);
      final x = (await store.outbox()).firstWhere((i) => i.text == 'x');
      expect(x.attempts, 1);
    });

    test('a trigger of another conversation is not one for this', () async {
      final gate = Completer<void>();
      repo.onSend = (item) async {
        if (item.conversation == _r2Dm) await gate.future;
        throw _offline;
      };
      await sender.sendText(_r2Dm, 'x');
      await _settle();
      // x is on its way; a send elsewhere comes while it is failing.
      await sender.sendText(kDm, 'a');
      await _settle();

      gate.complete();
      await _settle();

      expect(repo.sentTexts, ['x', 'a']);
    });

    test('a stall does not outlive what it held back', () async {
      await queue(1);
      await sender.flush();
      await _settle();
      await sender.discard('c1');

      online = true;
      await sender.sendText(kDm, 'b');
      await _settle();

      expect(repo.sentTexts, ['hello', 'b']);
      expect(await store.outbox(), isEmpty);
    });

    test('retry of a stalled conversation goes after the older ones', () async {
      await store.addOutbox(unsent('c1', minute: 1));
      await store.addOutbox(
        unsent(
          'c2',
          minute: 2,
          state: OutboxState.failed,
          errorCode: AppFailure.unknown,
        ),
      );
      await sender.flush();
      await _settle();
      expect(repo.sentIds, ['c1']);

      online = true;
      await sender.retry('c2');
      await _settle();

      expect(repo.sentIds, ['c1', 'c1', 'c2']);
      expect(await store.outbox(), isEmpty);
    });

    test('a retried item does not expire during this run', () async {
      await store.addOutbox(
        unsent(
          'c1',
          state: OutboxState.failed,
          errorCode: AppFailure.network,
          errorReason: 'expired',
        ),
      );
      now = at(60 + 24 * 60 + 1);

      // Offline again: queued, well over 24 h old.
      await sender.retry('c1');
      await _settle();
      expect((await only()).state, OutboxState.queued);

      online = true;
      await synced();
      expect(repo.sentIds, ['c1', 'c1']);
      expect(await store.outbox(), isEmpty);
    });

    test('a retried item that is discarded expires like any other', () async {
      await store.addOutbox(
        unsent('c1', state: OutboxState.failed, errorCode: AppFailure.unknown),
      );
      now = at(60 + 24 * 60 + 1);
      await sender.retry('c1');
      await _settle();
      await sender.discard('c1');
      // The same id again, as a new item.
      await store.addOutbox(unsent('c1'));

      await synced();
      expect((await only()).errorReason, 'expired');
    });

    test('flush with nothing queued does nothing', () async {
      await sender.flush();
      await _settle();
      expect(repo.sent, isEmpty);
    });

    test('flush after dispose does nothing', () async {
      await sender.sendText(kDm, 'a');
      await _settle();
      sender.dispose();
      online = true;
      await sender.flush();
      await synced();
      expect(repo.sent, hasLength(1));
      expect((await only()).state, OutboxState.queued);
    });

    test('discarded while waiting is not sent', () async {
      await sender.sendText(kDm, 'a');
      await _settle();
      await sender.discard((await only()).clientMsgId);
      online = true;
      await sender.flush();
      await _settle();
      expect(repo.sent, hasLength(1));
      expect(await store.outbox(), isEmpty);
    });

    test('the conversations of a room send independently', () async {
      await store.addOutbox(unsent('c1'));
      await store.addOutbox(unsent('c2', conversation: kNotice, minute: 1));
      await sender.flush();
      await _settle();
      expect(repo.sentIds, ['c1', 'c2']);
      online = true;
      await sender.flush();
      await _settle();
      expect(repo.sentIds.toSet(), {'c1', 'c2'});
      expect(await store.outbox(), isEmpty);
    });
  });

  group('the echo', () {
    test('echo of a timed-out send removes the pending bubble', () async {
      final item = await failed(AppFailure.unknown);
      expect(await lines(), ['failed hello']);

      await store.upsert([_accepted(item, 1)]);

      expect(await lines(), ['sent hello']);
      await sender.retry(item.clientMsgId);
      await _settle();
      expect(repo.sent, hasLength(1));
    });

    test('followed by a timeout does not bring the bubble back', () async {
      final gate = Completer<void>();
      repo.onSend = (_) async {
        await gate.future;
        throw _broken;
      };
      await sender.sendText(kDm, 'hello');
      await _settle();

      await store.upsert([_accepted(repo.sent.single, 1)]);
      gate.complete();
      await _settle();

      expect(await lines(), ['sent hello']);
      expect(await store.outbox(), isEmpty);
    });

    test('followed by the answer is one message', () async {
      final gate = Completer<void>();
      repo.onSend = (item) async {
        await gate.future;
        return _accepted(item, 1);
      };
      await sender.sendText(kDm, 'hello');
      await _settle();

      await store.upsert([_accepted(repo.sent.single, 1)]);
      gate.complete();
      await _settle();

      expect(await lines(), ['sent hello']);
    });
  });

  group('discard', () {
    test('discard removes the row', () async {
      final item = await failed(AppFailure.unknown);

      await sender.discard(item.clientMsgId);

      expect(await lines(), isEmpty);
      await sender.retry(item.clientMsgId);
      await _settle();
      expect(repo.sent, hasLength(1));
    });

    test('right after a retry still keeps it from going out', () async {
      final item = await failed(AppFailure.unknown);
      repo.onSend = null;

      unawaited(sender.retry(item.clientMsgId));
      await sender.discard(item.clientMsgId);
      await _settle();

      expect(repo.sent, hasLength(1));
      expect(await lines(), isEmpty);
    });

    test('just before the request still keeps it from going out', () async {
      final hooked = _TestStore(db);
      store = hooked;
      sender.dispose();
      sender = make();
      hooked.onUpdated = (item) {
        if (item.state == OutboxState.sending) {
          unawaited(sender.discard(item.clientMsgId));
        }
      };

      await sender.sendText(kDm, 'a');
      await _settle();

      expect(repo.sent, isEmpty);
      expect(await lines(), isEmpty);
    });

    test('a failure that comes later does not bring it back', () async {
      final gate = Completer<void>();
      repo.onSend = (_) async {
        await gate.future;
        throw _broken;
      };
      await sender.sendText(kDm, 'hello');
      await _settle();

      await sender.discard(repo.sent.single.clientMsgId);
      gate.complete();
      await _settle();

      expect(await lines(), isEmpty);
    });
  });

  test('leaving the room drops what is being sent', () async {
    final gate = Completer<void>();
    repo.onSend = (item) async {
      await gate.future;
      return _accepted(item, 1);
    };
    await sender.sendText(kDm, 'a');
    await sender.sendText(kDm, 'b');
    await _settle();

    await store.keepRooms({'r2'});
    gate.complete();
    await _settle();

    expect(repo.sentTexts, ['a']);
    expect(await lines(), isEmpty);
  });

  group('starting and stopping', () {
    test('sending rows become queued on start', () async {
      final gate = Completer<void>();
      repo.onSend = (item) async {
        await gate.future;
        return _accepted(item, 1);
      };
      await sender.sendText(kDm, 'a');
      await sender.sendText(kDm, 'b');
      await _settle();

      sender.dispose();
      gate.complete();
      await _settle();
      // Neither the result nor the next item.
      expect(await lines(), ['sending a', 'queued b']);
      expect(repo.sentTexts, ['a']);

      store.open(at(61));
      expect(await lines(), ['queued a', 'queued b']);
    });

    test('queued items survive restart and go out', () async {
      repo.onSend = (_) => Completer<ChatMessage>().future;
      await sender.sendText(kDm, 'a');
      await sender.sendText(kDm, 'b');
      await _settle();
      sender.dispose();
      expect(await lines(), ['sending a', 'queued b']);

      repo.onSend = null;
      sender = make();
      await _settle();

      expect(await lines(), ['sent a', 'sent b']);
      expect(repo.sentTexts, ['a', 'a', 'b']);
      expect(repo.sent[1].clientMsgId, repo.sent[0].clientMsgId);
    });

    test('at start only what is queued goes out', () async {
      await store.addOutbox(unsent('c1'));
      await store.addOutbox(unsent('c2', conversation: kNotice, minute: 1));
      await store.addOutbox(
        unsent(
          'c3',
          minute: 2,
          state: OutboxState.blocked,
          errorCode: 'CONTENT_BLOCKED',
        ),
      );
      await store.addOutbox(
        unsent(
          'c4',
          minute: 3,
          state: OutboxState.failed,
          errorCode: 'AGE_RESTRICTED',
        ),
      );
      await store.addOutbox(
        unsent('c5', minute: 4, state: OutboxState.sending),
      );

      sender.dispose();
      store.open(at(5));
      sender = make();
      await _settle();

      expect([for (final i in repo.sent) i.clientMsgId], ['c1', 'c2', 'c5']);
      expect(
        [for (final i in await store.outbox()) (i.state, i.errorCode)],
        [
          (OutboxState.blocked, 'CONTENT_BLOCKED'),
          (OutboxState.failed, 'AGE_RESTRICTED'),
        ],
      );
    });

    test('what is sent right away is not taken for a leftover', () async {
      await store.addOutbox(unsent('c1'));
      sender.dispose();
      sender = make();
      unawaited(sender.sendText(kDm, 'new'));
      await _settle();

      expect(await lines(), ['sent hello', 'sent new']);
      expect(repo.sent, hasLength(2));
    });

    test('nothing happens after dispose', () async {
      final item = await failed(AppFailure.unknown);
      final done = expectLater(sender.notices, emitsDone);
      sender
        ..dispose()
        ..dispose();

      await expectLater(
        sender.sendText(kDm, 'a'),
        throwsA(isA<AppFailure>().having((f) => f.code, 'code', 'UNKNOWN')),
      );
      await expectLater(
        sender.sendPhrase(kDm, 'p1', 'b'),
        throwsA(isA<AppFailure>()),
      );
      await sender.retry(item.clientMsgId);
      await sender.discard(item.clientMsgId);
      await _settle();

      await done;
      expect(repo.sent, hasLength(1));
      expect(await lines(), ['failed hello']);
    });

    test('nor of what was asked just before', () async {
      final item = await failed(AppFailure.unknown);
      unawaited(sender.retry(item.clientMsgId));
      // Disposed before it was stored: the caller keeps the text.
      final send = expectLater(
        sender.sendText(kDm, 'a'),
        throwsA(isA<AppFailure>()),
      );
      sender.dispose();
      await send;
      await _settle();
      expect(repo.sent, hasLength(1));
      expect(await lines(), ['failed hello']);

      await store.removeOutbox(item.clientMsgId);
      await store.addOutbox(unsent('c1'));
      make().dispose();
      await _settle();
      expect(await lines(), ['queued hello']);
    });

    test('a failure after dispose is told to nobody', () async {
      final gate = Completer<void>();
      repo.onSend = (item) async {
        await gate.future;
        throw AppFailure(
          item.conversation == kDm ? 'RATE_LIMITED' : 'ROOM_NOT_FOUND',
        );
      };
      await sender.sendText(kDm, 'a');
      await sender.sendText(kNotice, 'b');
      await _settle();
      expect(repo.sent, hasLength(2));

      sender.dispose();
      gate.complete();
      await _settle();

      expect(notices, isEmpty);
      expect(roomsRefreshed, 0);
      expect(await lines(), ['sending a']);
      expect(await lines(kNotice), ['sending b']);
    });

    test('a closed database at start is no error', () async {
      sender.dispose();
      await db.close();
      sender = make();
      await _settle();

      expect(repo.sent, isEmpty);
      await sender.flush();
      expect(repo.sent, isEmpty);
    });

    test('a closed database is no error', () async {
      final gate = Completer<void>();
      repo.onSend = (item) async {
        await gate.future;
        return _accepted(item, 1);
      };
      await sender.sendText(kDm, 'a');
      await _settle();

      await db.close();
      gate.complete();
      await sender.sendText(kDm, 'b');
      await sender.retry(repo.sent.single.clientMsgId);
      await sender.discard(repo.sent.single.clientMsgId);
      await _settle();

      expect(repo.sentTexts, ['a']);
    });
  });

  group('chatSenderProvider', () {
    late FakeSessionController session;
    late MockRoomRepository rooms;
    late List<Room> listed;

    ProviderContainer container() {
      session = FakeSessionController(
        const SessionReady(Me(id: kMe, onboarded: true)),
      );
      listed = const [
        Room(
          id: kRoom,
          isOwner: false,
          status: RoomStatus.open,
          memberCount: 2,
          capacity: 5,
          members: [],
        ),
      ];
      rooms = MockRoomRepository();
      when(() => rooms.listMine()).thenAnswer((_) async => listed);
      final c = ProviderContainer.test(
        overrides: [
          sessionControllerProvider.overrideWith(() => session),
          roomRepositoryProvider.overrideWithValue(rooms),
          wsClientProvider.overrideWithValue(null),
          clockProvider.overrideWithValue(() => at(60)),
          chatRepositoryProvider.overrideWithValue(repo),
          chatStoreProvider.overrideWith(
            (ref) => ref.watch(readyUserIdProvider) == null ? null : store,
          ),
        ],
      );
      // All that PetBridgeApp does for chat.
      return c
        ..listen(chatSyncProvider, (_, _) {}, fireImmediately: true)
        ..listen(chatSenderProvider, (_, _) {}, fireImmediately: true);
    }

    setUp(TestWidgetsFlutterBinding.ensureInitialized);

    test('sends for the ready user, and stops with the session', () async {
      final c = container();
      final gate = Completer<void>();
      repo.onSend = (item) async {
        await gate.future;
        return _accepted(item, 1);
      };
      final mine = c.read(chatSenderProvider)!;
      await mine.sendText(kDm, 'a');
      await _settle();
      expect((await only()).createdAt, at(60));

      session.current = const SessionUnauthenticated();
      expect(c.read(chatSenderProvider), isNull);
      gate.complete();
      await expectLater(mine.sendText(kDm, 'b'), throwsA(isA<AppFailure>()));
      await _settle();

      expect(repo.sentTexts, ['a']);
      expect(await lines(), ['sending a']);
    });

    test('a room that is gone is dropped with its unsent messages', () async {
      final c = container();
      await _settle();
      verify(() => rooms.listMine()).called(1);
      listed = const [];
      repo.failWith('ROOM_NOT_FOUND');

      await c.read(chatSenderProvider)!.sendText(kDm, 'a');
      await _settle();

      verify(() => rooms.listMine()).called(1);
      expect(c.read(roomsProvider).value, isEmpty);
      expect(await store.outbox(), isEmpty);
    });

    test('resuming the app sends what waits', () async {
      final c = container();
      var online = false;
      repo.onSend = (item) async =>
          online ? _accepted(item, repo.sent.length) : throw _offline;
      await c.read(chatSenderProvider)!.sendText(kDm, 'a');
      await _settle();
      expect((await only()).state, OutboxState.queued);

      online = true;
      TestWidgetsFlutterBinding.instance
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.paused)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await _settle();

      expect(await lines(), ['sent a']);
    });

    test('resuming after the session has ended sends nothing', () async {
      final c = container();
      repo.onSend = (_) async => throw _offline;
      await c.read(chatSenderProvider)!.sendText(kDm, 'a');
      await _settle();
      expect(repo.sent, hasLength(1));

      c.dispose();
      repo.onSend = null;
      TestWidgetsFlutterBinding.instance
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await _settle();

      expect(repo.sent, hasLength(1));
    });

    test('a room list that fails to load is no error', () async {
      final c = container();
      await _settle();
      when(() => rooms.listMine()).thenAnswer((_) async => throw _offline);
      repo.failWith('ROOM_NOT_FOUND');

      await c.read(chatSenderProvider)!.sendText(kDm, 'a');
      await _settle();

      expect((await only()).errorCode, 'ROOM_NOT_FOUND');
      expect(c.read(roomsProvider).value, hasLength(1));
    });
  });
}
