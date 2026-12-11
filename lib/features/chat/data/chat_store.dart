import 'dart:async';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/core/db/uuid_v7.dart';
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

  /// The cursor of the first catch-up. No longer read: unread does not
  /// depend on it since spec 6.9 changed (2026-12-02); kept so the schema
  /// stays as it is.
  final String? baseline;
}

/// What the server says about a stretch of a room or a conversation.
class ChatRange {
  const new({required this.messages, this.ids = const {}, this.from, this.to});

  final List<ChatMessage> messages;

  /// Between [from] and [to], both included, there is nothing but these.
  /// Nothing is claimed unless both are set.
  final Set<String> ids;
  final String? from;
  final String? to;
}

/// Reads and writes one user's [ChatDatabase]. Calls made after the close
/// do nothing and answer as if there were no data; the close waits for the
/// ones made before it.
class ChatStore {
  new(this._db, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final ChatDatabase _db;

  /// Now, for how far back unread messages count.
  final DateTime Function() _clock;

  /// Withdrawn message ids, kept so late events do not bring them back.
  final Set<String> _removed = {};

  /// Newer states of messages that are not stored, see [applyEvent]. Read
  /// and written inside transactions, so in their order; by message id.
  final Map<String, ChatMessage> _held = {};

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
    return _run(null, () async {
      await _db.transaction(() => _upsert(incoming));
      _release(incoming);
    });
  }

  /// Stores [ranges] and deletes others' messages that they leave out,
  /// except those in [arrived]; only those of [conversation] if it is given.
  /// [reachedStart] is about that conversation. All or nothing.
  Future<void> apply(
    String roomId,
    List<ChatRange> ranges, {
    required Set<String> arrived,
    Conversation? conversation,
    bool reachedStart = false,
    RoomSync? sync,
  }) => _run(null, () async {
    await _db.transaction(() async {
      for (final range in ranges) {
        await _upsert(range.messages);
      }
      for (final ChatRange(:ids, :from, :to) in ranges) {
        if (from == null || to == null) continue;
        await _reconcile(roomId, from, to, {...ids, ...arrived}, conversation);
      }
      if (conversation != null && reachedStart) {
        await _setReachedStart(conversation);
      }
      if (sync != null) await _saveSync(roomId, sync);
    });
    for (final range in ranges) {
      _release(range.messages);
    }
  });

  /// A translation or polish of [m] landed. Updates a stored message. One
  /// that is not stored is inserted only where the local history is without
  /// gaps: paging back starts at a conversation's oldest message, so it
  /// would never fill a gap behind this one. Otherwise the state is held
  /// back until [m] itself is stored. [overlap] is how far before the
  /// cursor a catch-up starts.
  Future<void> applyEvent(ChatMessage m, {required Duration overlap}) =>
      _run(null, () async {
        final stored = await _db.transaction(() async {
          if (_removed.contains(m.id)) return false;
          if (!await _isStored(m.id) && !await _continues(m, overlap)) {
            _held[m.id] = mergeMessage(_held[m.id], m);
            return false;
          }
          await _upsert([m]);
          return true;
        });
        if (stored) _release([m]);
      });

  Future<bool> _isStored(String id) async {
    final query = _db.select(_db.messages)..where((t) => t.id.equals(id));
    return await query.getSingleOrNull() != null;
  }

  /// Whether there can be no gap between [m] and the stored messages of its
  /// conversation that a catch-up would not fill.
  Future<bool> _continues(ChatMessage m, Duration overlap) async {
    final sync = await _sync(m.conversation.roomId);
    if (!sync.synced) return false;
    final cursor = sync.cursor;
    if (cursor == null) return true;
    final edge = await _edge(m.conversation);
    if (edge.reachedStart) return true;
    final start =
        edge.oldest ?? uuidV7Floor(uuidV7Time(cursor).subtract(overlap));
    return m.id.compareTo(start) >= 0;
  }

  /// [stored] are in the database now, with what was held for them.
  void _release(List<ChatMessage> stored) {
    for (final m in stored) {
      _held.remove(m.id);
    }
  }

  Future<void> _upsert(List<ChatMessage> messages) async {
    for (final chunk in _chunks(messages)) {
      await _upsertChunk(chunk);
    }
  }

  Future<void> _upsertChunk(List<ChatMessage> incoming) async {
    final known = await (_db.select(
      _db.messages,
    )..where((t) => t.id.isIn({for (final m in incoming) m.id}))).get();
    final merged = {for (final row in known) row.id: _message(row)};
    for (final m in incoming) {
      final old = switch (_held[m.id]) {
        null => merged[m.id],
        final held => mergeMessage(merged[m.id], held),
      };
      merged[m.id] = mergeMessage(old, m);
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
    _held.remove(id);
    return _run(
      null,
      () => (_db.delete(
        _db.messages,
      )..where((t) => t.roomId.equals(roomId) & t.id.equals(id))).go(),
    );
  }

  /// Deletes others' messages of the room (or of [conversation]) with an id
  /// in [from]..[to], both included, that are not in [keep].
  @visibleForTesting
  Future<void> reconcile(
    String roomId, {
    required String from,
    required String to,
    required Set<String> keep,
    Conversation? conversation,
  }) => _run(
    null,
    () =>
        _db.transaction(() => _reconcile(roomId, from, to, keep, conversation)),
  );

  Future<void> _reconcile(
    String roomId,
    String from,
    String to,
    Set<String> keep,
    Conversation? conversation,
  ) async {
    final m = _db.messages;
    final inRange =
        m.roomId.equals(roomId) &
        m.mine.equals(false) &
        m.id.isBetweenValues(from, to);
    final query = _db.selectOnly(m)
      ..addColumns([m.id])
      ..where(
        conversation == null
            ? inRange
            : inRange & m.conversationKey.equals(conversation.key),
      );
    final ids = await query.map((row) => row.read(m.id)!).get();
    // Not `NOT IN (keep)`: that can be too long for one statement.
    final gone = ids.where((id) => !keep.contains(id)).toList();
    for (final chunk in _chunks(gone)) {
      await (_db.delete(m)..where((t) => t.id.isIn(chunk))).go();
    }
  }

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

  Future<String?> newestId(String roomId) =>
      _idOf(roomId, _db.messages.id.max());

  Future<String?> oldestId(String roomId) =>
      _idOf(roomId, _db.messages.id.min());

  Future<String?> _idOf(String roomId, Expression<String> id) => _run(null, () {
    final query = _db.selectOnly(_db.messages)
      ..addColumns([id])
      ..where(_db.messages.roomId.equals(roomId));
    return query.map((row) => row.read(id)).getSingle();
  });

  /// Where the local history of [c] begins, and whether that is the very
  /// first message.
  Future<({String? oldest, bool reachedStart})> edge(Conversation c) =>
      _run((oldest: null, reachedStart: false), () => _edge(c));

  Future<({String? oldest, bool reachedStart})> _edge(Conversation c) async {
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
  }

  @visibleForTesting
  Future<void> setReachedStart(Conversation c) =>
      _run(null, () => _setReachedStart(c));

  Future<void> _setReachedStart(Conversation c) => _db
      .into(_db.conversations)
      .insertOnConflictUpdate(
        ConversationsCompanion.insert(
          roomId: c.roomId,
          conversationKey: c.key,
          reachedStart: const Value(true),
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
          ..where(
            _db.messages.roomId.equals(roomId) &
                _db.messages.conversationKey
                    .like('${ReplyConversation.prefix}%')
                    .not(),
          )
          ..groupBy([_db.messages.conversationKey]);
        final rows = await (_db.select(
          _db.messages,
        )..where((t) => t.id.isInQuery(newest))).get();
        return {for (final row in rows) row.conversationKey: _message(row)};
      });

  /// Per notice id, how many replies it has here and the newest two of
  /// them, oldest first.
  Stream<Map<String, ({int count, List<ChatMessage> latest})>>
  watchReplySummary(String roomId) => _watch([_db.messages], () async {
    final rows =
        await (_db.select(_db.messages)
              ..where(
                (t) =>
                    t.roomId.equals(roomId) &
                    t.conversationKey.like('${ReplyConversation.prefix}%'),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
    final out = <String, ({int count, List<ChatMessage> latest})>{};
    for (final row in rows) {
      final parent = row.conversationKey.substring(
        ReplyConversation.prefix.length,
      );
      final seen = out[parent];
      final latest = [...?seen?.latest, _message(row)];
      out[parent] = (
        count: (seen?.count ?? 0) + 1,
        latest: latest.length > 2 ? latest.sublist(latest.length - 2) : latest,
      );
    }
    return out;
  });

  // Unread

  /// How far back an unread message counts (spec 6.9).
  static const unreadWindow = Duration(days: 7);

  /// How many messages from others each conversation of [roomId] has that
  /// are unread, by [Conversation.key]; conversations without any are left
  /// out (spec 6.9). A message is unread when it is newer than all of: the
  /// conversation's `last_read_id`, the user's own newest message there, and
  /// [unreadWindow] ago. So what came while signed out, or before this
  /// install, counts until the user reads or answers it.
  Stream<Map<String, int>> watchUnread(String roomId) =>
      _watch([_db.messages, _db.conversations], () async {
        final floor = uuidV7Floor(_clock().toUtc().subtract(unreadWindow));
        final rows = await _db
            .customSelect(
              'SELECT m.conversation_key AS k, COUNT(*) AS n FROM messages m '
              'LEFT JOIN conversations c ON c.room_id = m.room_id '
              'AND c.conversation_key = m.conversation_key '
              'WHERE m.room_id = ?1 AND m.mine = 0 '
              // Replies are told about in the inbox, not counted here.
              "AND m.conversation_key NOT LIKE 'reply:%' "
              "AND m.id > MAX(?2, COALESCE(c.last_read_id, ''), "
              'COALESCE((SELECT MAX(o.id) FROM messages o '
              'WHERE o.room_id = m.room_id '
              'AND o.conversation_key = m.conversation_key '
              "AND o.mine = 1), '')) "
              'GROUP BY m.conversation_key',
              variables: [Variable<String>(roomId), Variable<String>(floor)],
              readsFrom: {_db.messages, _db.conversations},
            )
            .get();
        return {for (final r in rows) r.read<String>('k'): r.read<int>('n')};
      });

  /// Marks everything of [c] up to message [id] as read. Only moves
  /// forward: an older [id] than the one stored changes nothing.
  Future<void> markRead(Conversation c, String id) => _run(
    null,
    () => _db.transaction(() async {
      final state =
          await (_db.select(_db.conversations)..where(
                (t) =>
                    t.roomId.equals(c.roomId) & t.conversationKey.equals(c.key),
              ))
              .getSingleOrNull();
      final read = state?.lastReadId;
      if (read != null && read.compareTo(id) >= 0) return;
      await _db
          .into(_db.conversations)
          .insertOnConflictUpdate(
            ConversationsCompanion.insert(
              roomId: c.roomId,
              conversationKey: c.key,
              lastReadId: Value(id),
            ),
          );
    }),
  );

  // Sync state

  Future<RoomSync> sync(String roomId) =>
      _run(const RoomSync(synced: false), () => _sync(roomId));

  Future<RoomSync> _sync(String roomId) async {
    final row = await (_db.select(
      _db.roomSyncs,
    )..where((t) => t.roomId.equals(roomId))).getSingleOrNull();
    if (row == null) return const RoomSync(synced: false);
    return RoomSync(
      synced: row.synced,
      cursor: row.cursor,
      baseline: row.baseline,
    );
  }

  Future<void> saveSync(String roomId, RoomSync sync) =>
      _run(null, () => _saveSync(roomId, sync));

  Future<void> _saveSync(String roomId, RoomSync sync) => _db
      .into(_db.roomSyncs)
      .insert(
        RoomSyncRow(
          roomId: roomId,
          synced: sync.synced,
          cursor: sync.cursor,
          baseline: sync.baseline,
        ),
        mode: InsertMode.insertOrReplace,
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

  // Phrases

  /// The cached phrase book as JSON, if there is one.
  Future<String?> cachedPhrases() => _run(null, () async {
    final row = await (_db.select(
      _db.phrases,
    )..where((t) => t.id.equals(0))).getSingleOrNull();
    return row?.json;
  });

  /// Keeps the phrase book [json] of [version], replacing the cached one.
  Future<void> savePhrases(String version, String json) => _run(
    null,
    () => _db
        .into(_db.phrases)
        .insertOnConflictUpdate(
          PhrasesCompanion.insert(
            id: const Value(0),
            version: version,
            json: json,
          ),
        ),
  );

  // Cleaning up

  /// Deletes every message [userId] sent, in every room (the user blocked
  /// them). The user's own messages and the outbox stay.
  Future<void> removeFromSender(String userId) => _run(
    null,
    () => _db.transaction(() async {
      await (_db.delete(
        _db.messages,
      )..where((t) => t.senderId.equals(userId))).go();
      _held.removeWhere((_, m) => m.senderId == userId);
    }),
  );

  /// Forgets how far [roomId] was caught up, and the history of the DM with
  /// [peerId] and of the room's notices, so the next catch-up and scrolling
  /// back fetch them again without gaps (the user unblocked [peerId]). The
  /// unread baseline and read marks stay, so nothing already read counts
  /// as new; other DMs and the outbox stay too.
  Future<void> resetPeerHistory(String roomId, String peerId) => _run(
    null,
    () => _db.transaction(() async {
      final keys = [peerId, NoticeConversation.noticeKey];
      await (_db.update(
        _db.roomSyncs,
      )..where((t) => t.roomId.equals(roomId))).write(
        const RoomSyncsCompanion(synced: Value(false), cursor: Value(null)),
      );
      await (_db.update(_db.conversations)..where(
            (t) => t.roomId.equals(roomId) & t.conversationKey.isIn(keys),
          ))
          .write(const ConversationsCompanion(reachedStart: Value(false)));
      await (_db.delete(_db.messages)..where(
            (t) => t.roomId.equals(roomId) & t.conversationKey.isIn(keys),
          ))
          .go();
    }),
  );

  /// Deletes everything about a room the user left.
  @visibleForTesting
  Future<void> deleteRoom(String roomId) => _run(
    null,
    () => _deleteRooms((id) => id == roomId, (id) => id.equals(roomId)),
  );

  /// Deletes everything about rooms that are not in [roomIds].
  Future<void> keepRooms(Set<String> roomIds) => _run(
    null,
    () => _deleteRooms(
      (id) => !roomIds.contains(id),
      (id) => id.isNotIn(roomIds),
    ),
  );

  /// [test] in Dart and as [sql].
  Future<void> _deleteRooms(
    bool Function(String roomId) test,
    Expression<bool> Function(Expression<String> roomId) sql,
  ) => _db.transaction(() async {
    await _db.batch((b) {
      b
        ..deleteWhere(_db.messages, (t) => sql(t.roomId))
        ..deleteWhere(_db.outbox, (t) => sql(t.roomId))
        ..deleteWhere(_db.roomSyncs, (t) => sql(t.roomId))
        ..deleteWhere(_db.conversations, (t) => sql(t.roomId));
    });
    _held.removeWhere((_, m) => test(m.conversation.roomId));
  });

  /// Deletes messages sent before [before].
  @visibleForTesting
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

/// For statements with a variable per item: SQLite takes 32766 of them.
Iterable<List<T>> _chunks<T>(List<T> items) sync* {
  const size = 500;
  for (var i = 0; i < items.length; i += size) {
    yield items.sublist(i, min(i + size, items.length));
  }
}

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
  final clock = ref.read(clockProvider);
  return ChatStore(databases.open(userId), clock: clock)..open(clock());
});
