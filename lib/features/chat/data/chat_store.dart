import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/application/message_merge.dart';
import 'package:petbridge/features/chat/data/chat_database.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';

/// How far a room has been caught up.
class RoomSync {
  const new({required this.synced, this.cursor, this.baseline});

  /// False until the first catch-up has finished.
  final bool synced;

  /// Everything up to this id is local. `null` when the room was empty.
  final String? cursor;

  /// The cursor of the first catch-up: what is older counts as read.
  final String? baseline;
}

/// Reads and writes one user's [ChatDatabase]. Calls made after the close
/// do nothing and answer as if there were no data; the close waits for the
/// ones made before it.
class ChatStore {
  new(this._db);

  final ChatDatabase _db;

  /// Withdrawn message ids, kept so late events do not bring them back.
  final Set<String> _removed = {};

  /// Finishes before any other call runs.
  Future<void> _opened = Future.value();

  /// Gets the stored data ready for a new run: drops messages that are too
  /// old and puts what was being sent back in the queue. Later calls wait
  /// for it.
  void open(DateTime now) {
    _opened = _guard(null, () async {
      // Best effort, and one must not stop the other. If the database is
      // broken the next call reports it.
      try {
        await (_db.update(_db.outbox)
              ..where((t) => t.state.equalsValue(OutboxState.sending)))
            .write(const OutboxCompanion(state: Value(OutboxState.queued)));
      } on Object catch (_) {}
      try {
        await _prune(now.subtract(const Duration(days: 30)));
      } on Object catch (_) {}
    });
  }

  // Messages

  /// Inserts or merges [messages], whatever their source. The user's own
  /// messages replace their outbox items in the same transaction.
  Future<void> upsert(Iterable<ChatMessage> messages) {
    final incoming = messages.toList();
    if (incoming.isEmpty) return Future.value();
    return _run(null, () => _db.transaction(() => _upsert(incoming)));
  }

  Future<void> _upsert(List<ChatMessage> incoming) async {
    final known = await (_db.select(
      _db.messages,
    )..where((t) => t.id.isIn({for (final m in incoming) m.id}))).get();
    final merged = {for (final row in known) row.id: _message(row)};
    for (final m in incoming) {
      merged[m.id] = mergeMessage(merged[m.id], m);
    }
    final sent = {
      for (final m in merged.values)
        if (m.mine) ?m.clientMsgId,
    };
    await _db.batch((b) {
      b
        // Replaces the whole row, so a value that became null is cleared.
        ..insertAll(_db.messages, [
          for (final m in merged.values)
            if (!_removed.contains(m.id)) _messageRow(m),
        ], mode: InsertMode.insertOrReplace)
        // Also for a removed message: the server has it, so it was sent.
        ..deleteWhere(_db.outbox, (t) => t.clientMsgId.isIn(sent));
    });
  }

  /// Deletes a withdrawn message and keeps it out from now on.
  Future<void> remove(String roomId, String id) {
    _removed.add(id);
    return _run(
      null,
      () => (_db.delete(
        _db.messages,
      )..where((t) => t.roomId.equals(roomId) & t.id.equals(id))).go(),
    );
  }

  /// Deletes others' messages of the room (or of [conversation]) with an id
  /// in [from]..[to], both included, that are not in [keep].
  Future<void> reconcile(
    String roomId, {
    required String from,
    required String to,
    required Set<String> keep,
    Conversation? conversation,
  }) => _run(
    null,
    () =>
        (_db.delete(_db.messages)..where((t) {
              final inRange =
                  t.roomId.equals(roomId) &
                  t.mine.equals(false) &
                  t.id.isBetweenValues(from, to) &
                  t.id.isNotIn(keep);
              return conversation == null
                  ? inRange
                  : inRange & t.conversationKey.equals(conversation.key);
            }))
            .go(),
  );

  /// The oldest message sent at or after [since] that the server may still
  /// change. Mirrors [ChatMessage.unsettled].
  Future<String?> oldestUnsettled(String roomId, DateTime since) =>
      _run(null, () {
        final oldest = _db.messages.id.min();
        final query = _db.selectOnly(_db.messages)
          ..addColumns([oldest])
          ..where(
            _db.messages.roomId.equals(roomId) &
                _db.messages.createdAt.isBiggerOrEqualValue(
                  since.microsecondsSinceEpoch,
                ) &
                _db.messages.deliveryId.isNotNull() &
                (_db.messages.translation
                        .equalsValue(TranslationStatus.done)
                        .not() |
                    _db.messages.polish.equalsValue(PolishStatus.pending)),
          );
        return query.map((row) => row.read(oldest)).getSingle();
      });

  Future<String?> newestId(String roomId) => _run(null, () {
    final newest = _db.messages.id.max();
    final query = _db.selectOnly(_db.messages)
      ..addColumns([newest])
      ..where(_db.messages.roomId.equals(roomId));
    return query.map((row) => row.read(newest)).getSingle();
  });

  /// Where the local history of [c] begins, and whether that is the very
  /// first message.
  Future<({String? oldest, bool reachedStart})> edge(Conversation c) => _run(
    (oldest: null, reachedStart: false),
    () async {
      final oldest = _db.messages.id.min();
      final query = _db.selectOnly(_db.messages)
        ..addColumns([oldest])
        ..where(
          _db.messages.roomId.equals(c.roomId) &
              _db.messages.conversationKey.equals(c.key),
        );
      final id = await query.map((row) => row.read(oldest)).getSingle();
      final state =
          await (_db.select(_db.conversations)..where(
                (t) =>
                    t.roomId.equals(c.roomId) & t.conversationKey.equals(c.key),
              ))
              .getSingleOrNull();
      return (oldest: id, reachedStart: state?.reachedStart ?? false);
    },
  );

  Future<void> setReachedStart(Conversation c) => _run(
    null,
    () => _db
        .into(_db.conversations)
        .insertOnConflictUpdate(
          ConversationsCompanion.insert(
            roomId: c.roomId,
            conversationKey: c.key,
            reachedStart: const Value(true),
          ),
        ),
  );

  /// Sent messages by id, then the outbox by creation time.
  Stream<List<ChatEntry>> watch(Conversation c) =>
      _watch([_db.messages, _db.outbox], () {
        // One transaction, so a message and its outbox item never show
        // together or go missing together.
        return _db.transaction(() async {
          final sent =
              await (_db.select(_db.messages)
                    ..where(
                      (t) =>
                          t.roomId.equals(c.roomId) &
                          t.conversationKey.equals(c.key),
                    )
                    ..orderBy([(t) => OrderingTerm.asc(t.id)]))
                  .get();
          final unsent =
              await (_outboxQuery()..where(
                    (t) =>
                        t.roomId.equals(c.roomId) &
                        t.conversationKey.equals(c.key),
                  ))
                  .get();
          return [
            for (final row in sent) SentEntry(_message(row)),
            for (final row in unsent) UnsentEntry(_outboxItem(row)),
          ];
        });
      });

  /// The newest message of each conversation, by [Conversation.key].
  Stream<Map<String, ChatMessage>> watchLast(String roomId) =>
      _watch([_db.messages], () async {
        final newest = _db.selectOnly(_db.messages)
          ..addColumns([_db.messages.id.max()])
          ..where(_db.messages.roomId.equals(roomId))
          ..groupBy([_db.messages.conversationKey]);
        final rows = await (_db.select(
          _db.messages,
        )..where((t) => t.id.isInQuery(newest))).get();
        return {for (final row in rows) row.conversationKey: _message(row)};
      });

  // Sync state

  Future<RoomSync> sync(String roomId) =>
      _run(const RoomSync(synced: false), () async {
        final row = await (_db.select(
          _db.roomSyncs,
        )..where((t) => t.roomId.equals(roomId))).getSingleOrNull();
        if (row == null) return const RoomSync(synced: false);
        return RoomSync(
          synced: row.synced,
          cursor: row.cursor,
          baseline: row.baseline,
        );
      });

  Future<void> saveSync(String roomId, RoomSync sync) => _run(
    null,
    () => _db
        .into(_db.roomSyncs)
        .insert(
          RoomSyncRow(
            roomId: roomId,
            synced: sync.synced,
            cursor: sync.cursor,
            baseline: sync.baseline,
          ),
          mode: InsertMode.insertOrReplace,
        ),
  );

  // Outbox

  Future<void> addOutbox(OutboxItem item) =>
      _run(null, () => _db.into(_db.outbox).insert(_outboxRow(item)));

  /// Does nothing when the item is gone, e.g. because its echo arrived.
  Future<void> updateOutbox(OutboxItem item) => _run(
    null,
    () =>
        (_db.update(_db.outbox)
              ..where((t) => t.clientMsgId.equals(item.clientMsgId)))
            .write(_outboxRow(item).toCompanion(false)),
  );

  Future<void> removeOutbox(String clientMsgId) => _run(
    null,
    () => (_db.delete(
      _db.outbox,
    )..where((t) => t.clientMsgId.equals(clientMsgId))).go(),
  );

  Future<OutboxItem?> outboxItem(String clientMsgId) => _run(null, () async {
    final row = await (_db.select(
      _db.outbox,
    )..where((t) => t.clientMsgId.equals(clientMsgId))).getSingleOrNull();
    return row == null ? null : _outboxItem(row);
  });

  /// Everything unsent, oldest first.
  Future<List<OutboxItem>> outbox() =>
      _run(const [], () => _outboxQuery().map(_outboxItem).get());

  SimpleSelectStatement<$OutboxTable, OutboxRow> _outboxQuery() =>
      _db.select(_db.outbox)..orderBy([
        (t) => OrderingTerm.asc(t.createdAt),
        (t) => OrderingTerm.asc(t.rowId),
      ]);

  // Cleaning up

  /// Deletes everything about a room the user left.
  Future<void> deleteRoom(String roomId) =>
      _run(null, () => _deleteWhereRoom((id) => id.equals(roomId)));

  /// Deletes everything about rooms that are not in [roomIds].
  Future<void> keepRooms(Set<String> roomIds) =>
      _run(null, () => _deleteWhereRoom((id) => id.isNotIn(roomIds)));

  Future<void> _deleteWhereRoom(
    Expression<bool> Function(Expression<String> roomId) test,
  ) => _db.batch((b) {
    b
      ..deleteWhere(_db.messages, (t) => test(t.roomId))
      ..deleteWhere(_db.outbox, (t) => test(t.roomId))
      ..deleteWhere(_db.roomSyncs, (t) => test(t.roomId))
      ..deleteWhere(_db.conversations, (t) => test(t.roomId));
  });

  /// Deletes messages sent before [before].
  Future<void> prune(DateTime before) => _run(null, () => _prune(before));

  Future<void> _prune(DateTime before) => _db.transaction(() async {
    final old = _db.messages.createdAt.isSmallerThanValue(
      before.microsecondsSinceEpoch,
    );
    // Their local history no longer reaches the first message.
    final shortened = _db.selectOnly(_db.messages)
      ..addColumns([const Constant(1)])
      ..where(
        old &
            _db.messages.roomId.equalsExp(_db.conversations.roomId) &
            _db.messages.conversationKey.equalsExp(
              _db.conversations.conversationKey,
            ),
      );
    await (_db.update(_db.conversations)..where((_) => existsQuery(shortened)))
        .write(const ConversationsCompanion(reachedStart: Value(false)));
    await (_db.delete(_db.messages)..where((_) => old)).go();
  });

  // Plumbing

  Future<T> _run<T>(T closed, Future<T> Function() body) =>
      _guard(closed, () async {
        await _opened;
        return await body();
      });

  Future<T> _guard<T>(T closed, Future<T> Function() body) async {
    if (_db.isClosed) return closed;
    try {
      return await _db.track(body);
    } on Object {
      // Nobody waits for the outcome of a call that outlived its store.
      if (_db.isClosed) return closed;
      rethrow;
    }
  }

  /// Emits [read] now and after every change to [tables], until the
  /// database closes. Unlike drift's own query streams it never makes the
  /// close wait for a paused listener (Riverpod pauses providers nobody
  /// watches), and it leaves no timers behind.
  Stream<T> _watch<T>(
    List<TableInfo<Table, Object?>> tables,
    Future<T> Function() read,
  ) => Stream.multi((controller) {
    if (_db.isClosed) {
      unawaited(controller.close());
      return;
    }
    var reading = false;
    var stale = false;

    Future<void> refresh() async {
      stale = true;
      if (reading) return;
      reading = true;
      while (stale && !controller.isPaused && !controller.isClosed) {
        stale = false;
        try {
          final value = await _run<T?>(null, read);
          // Changed while reading: the next read is the one that counts.
          if (stale || _db.isClosed || value == null) continue;
          controller.add(value);
        } on Object catch (e, st) {
          controller.addError(e, st);
        }
      }
      reading = false;
    }

    final changes = _db
        .tableUpdates(TableUpdateQuery.onAllTables(tables))
        .listen((_) => unawaited(refresh()), onDone: controller.close);
    controller
      ..onResume = () {
        if (stale) unawaited(refresh());
      }
      ..onCancel = changes.cancel;
    unawaited(refresh());
  });
}

ChatMessage _message(MessageRow row) => ChatMessage(
  id: row.id,
  conversation: Conversation.of(row.roomId, row.conversationKey),
  senderId: row.senderId,
  senderNickname: row.senderNickname,
  senderPet: row.senderPet,
  mine: row.mine,
  kind: row.kind,
  phraseId: row.phraseId,
  srcLang: row.srcLang,
  text: row.body,
  clientMsgId: row.clientMsgId,
  polishRequested: row.polishRequested,
  createdAt: _time(row.createdAt),
  delivery: switch (row.deliveryId) {
    null => null,
    final id => ChatDelivery(
      id: id,
      targetLang: row.targetLang!,
      baseText: row.baseText,
      translation: row.translation!,
      polishedText: row.polishedText,
      polish: row.polish!,
    ),
  },
);

MessageRow _messageRow(ChatMessage m) => MessageRow(
  id: m.id,
  roomId: m.conversation.roomId,
  conversationKey: m.conversation.key,
  senderId: m.senderId,
  senderNickname: m.senderNickname,
  senderPet: m.senderPet,
  mine: m.mine,
  kind: m.kind,
  phraseId: m.phraseId,
  srcLang: m.srcLang,
  body: m.text,
  clientMsgId: m.clientMsgId,
  polishRequested: m.polishRequested,
  createdAt: m.createdAt.microsecondsSinceEpoch,
  deliveryId: m.delivery?.id,
  targetLang: m.delivery?.targetLang,
  baseText: m.delivery?.baseText,
  translation: m.delivery?.translation,
  polishedText: m.delivery?.polishedText,
  polish: m.delivery?.polish,
);

OutboxItem _outboxItem(OutboxRow row) => OutboxItem(
  clientMsgId: row.clientMsgId,
  conversation: Conversation.of(row.roomId, row.conversationKey),
  kind: row.kind,
  text: row.body,
  phraseId: row.phraseId,
  polish: row.polish,
  createdAt: _time(row.createdAt),
  state: row.state,
  attempts: row.attempts,
  errorCode: row.errorCode,
  errorReason: row.errorReason,
);

OutboxRow _outboxRow(OutboxItem item) => OutboxRow(
  clientMsgId: item.clientMsgId,
  roomId: item.conversation.roomId,
  conversationKey: item.conversation.key,
  kind: item.kind,
  body: item.text,
  phraseId: item.phraseId,
  polish: item.polish,
  createdAt: item.createdAt.microsecondsSinceEpoch,
  state: item.state,
  attempts: item.attempts,
  errorCode: item.errorCode,
  errorReason: item.errorReason,
);

DateTime _time(int micros) =>
    DateTime.fromMicrosecondsSinceEpoch(micros, isUtc: true);

/// The signed-in user's store; `null` unless the session is ready. The
/// database is closed when the user changes.
final chatStoreProvider = Provider<ChatStore?>((ref) {
  final userId = ref.watch(readyUserIdProvider);
  if (userId == null) return null;
  final databases = ref.watch(chatDatabasesProvider);
  // Closing fails when opening did; there is nothing left to do about it.
  ref.onDispose(() => databases.close(userId).ignore());
  return ChatStore(databases.open(userId))..open(ref.read(clockProvider)());
});
