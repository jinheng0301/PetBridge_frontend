import 'dart:async';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/core/db/uuid_v7.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/realtime/ws_frame.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/data/chat_repository.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';

/// One listed room. Leaving and joining again makes a new one, so whatever
/// was still running for the old one finds itself gone.
class _Room {
  new(this.id);

  final String id;

  /// The room is no longer listed.
  bool gone = false;

  /// Its snapshot has arrived since it last went stale, so live messages
  /// come in.
  bool subscribed = false;

  /// Caught up since the snapshot: the only time a live message may move
  /// the cursor. Until then the room is stale.
  bool live = false;

  /// Bumped whenever the room goes stale.
  int staleCount = 0;

  /// As saved; set while [live].
  RoomSync sync = const RoomSync(synced: false);

  /// The running catch-up; completes with its failure.
  Future<AppFailure?>? running;
  bool runAgain = false;

  /// Every open set is told the ids of the messages that are stored.
  final arrivals = <Set<String>>[];

  void becomeStale() {
    subscribed = false;
    live = false;
    staleCount++;
  }
}

/// Everything a catch-up fetched, not yet stored.
typedef _Fetched = ({String? newest, List<ChatRange> ranges});

/// Work for a room that is gone (or a sync that is disposed) stops here.
class _Dropped implements Exception {
  const new();
}

/// Keeps the [ChatStore] up to date (spec 6.7): stores live messages, and
/// catches up over REST after every room snapshot.
///
/// Each room has a saved cursor: everything up to it is in the store. Only
/// a finished catch-up or a live message of a caught-up room moves it.
class ChatSync {
  new({
    required this._store,
    required this._repository,
    required Stream<ChatSignal> signals,
    required this._clock,
  }) {
    _signals = signals.listen(_onSignal);
  }

  /// The most the server returns.
  static const _catchUpLimit = 100;

  /// Messages written at the same time may become visible out of order.
  static const _overlap = Duration(seconds: 10);
  static const _unsettledFor = Duration(hours: 24);

  /// The very beginning, as the server's `after`.
  static final String _beginning = uuidV7Floor(
    DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
  );

  final ChatStore _store;
  final ChatRepository _repository;
  final DateTime Function() _clock;
  late final StreamSubscription<ChatSignal> _signals;
  final _rooms = <String, _Room>{};
  bool _disposed = false;

  /// The rooms the user is in: deletes the data of all others.
  void setRooms(Set<String> roomIds) {
    if (_disposed) return;
    _rooms.removeWhere((id, room) {
      if (roomIds.contains(id)) return false;
      room.gone = true;
      return true;
    });
    for (final id in roomIds) {
      _rooms.putIfAbsent(id, () => _Room(id));
    }
    _store.keepRooms(roomIds).ignore();
  }

  /// Fetches what was missed in [roomId]. Fails silently: the next snapshot
  /// or [openConversation] tries again. While it runs, more calls add up to
  /// one more run.
  @visibleForTesting
  Future<void> catchUp(String roomId) async {
    final room = _rooms[roomId];
    if (room != null) await _catchUp(room);
  }

  /// The user unblocked [peerId]: forget the room's history with them and
  /// catch up again, so what they sent before shows. Fails silently, like
  /// [catchUp].
  Future<void> forgetPeer(String roomId, String peerId) async {
    final room = _rooms[roomId];
    if (room == null) return;
    await _store.resetPeerHistory(roomId, peerId);
    await _catchUp(room);
  }

  /// Fetches the newest messages of [c], after catching up if its room is
  /// stale. Throws [AppFailure]; what is in the store can still be shown.
  Future<void> openConversation(Conversation c) =>
      _forRoom(c, null, (room) async {
        if (!room.live) {
          final failure = await _checked(
            room,
            () => room.running ?? _catchUp(room),
          );
          if (failure != null) throw failure;
        }
        await _watchingArrivals(room, (arrived) async {
          final known = await _checked(room, () => _store.newestId(room.id));
          final page = await _checked(
            room,
            () => _repository.list(room.id, conversation: c),
          );
          await _apply(
            room,
            [
              ChatRange(
                messages: page.items,
                ids: page.ids.toSet(),
                // Without more the page is all there is, so nothing is too old
                // for it.
                from: page.hasMore ? page.ids.firstOrNull : '',
                to: _max(page.ids.lastOrNull, known),
              ),
            ],
            arrived: arrived,
            conversation: c,
            reachedStart: !page.hasMore,
          );
        });
      });

  /// Fetches what is older than the store's messages of [c]. Returns
  /// whether there is still more. Throws [AppFailure].
  Future<bool> loadOlder(Conversation c) => _forRoom(c, false, (room) async {
    await room.running;
    final edge = await _checked(room, () => _store.edge(c));
    if (edge.reachedStart) return false;
    var before = edge.oldest;
    while (true) {
      final page = await _checked(
        room,
        () => _repository.list(room.id, conversation: c, before: before),
      );
      await _apply(
        room,
        [ChatRange(messages: page.items)],
        conversation: c,
        reachedStart: !page.hasMore,
      );
      if (!page.hasMore) return false;
      if (page.items.isNotEmpty) return true;
      // Nothing the app understands: the store's oldest is still the same,
      // so the next call would get this page again.
      final oldest = page.ids.firstOrNull;
      before = _movedOn(
        oldest,
        before == null || (oldest?.compareTo(before) ?? 0) < 0,
      );
    }
  });

  /// Asks the server to polish [m] and stores the view it answers with (the
  /// merge only moves forward, so a `message.polished` that came first
  /// stays). If the delivery is not ready or not there, the newest page is
  /// fetched again. Throws [AppFailure].
  Future<void> polish(ChatMessage m) async {
    final id = m.delivery?.id;
    if (id == null) throw const AppFailure(AppFailure.unknown);
    try {
      final view = await _repository.polish(id);
      final room = _rooms[m.conversation.roomId];
      // A room the user has left keeps no data.
      if (room == null || _isGone(room)) return;
      await _store.upsert([view]);
    } on Object catch (e) {
      final failure = AppFailure.from(e);
      if (failure.code == 'POLISH_NOT_READY' ||
          failure.code == 'DELIVERY_NOT_FOUND') {
        try {
          await openConversation(m.conversation);
        } on AppFailure {
          // The original failure is the one to show.
        }
      }
      throw failure;
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    unawaited(_signals.cancel());
  }

  // --- live ---------------------------------------------------------------

  void _onSignal(ChatSignal signal) {
    if (_disposed) return;
    switch (signal) {
      case ChatFrame(:final frame):
        _onFrame(frame);
      case RoomSynced(:final roomId):
        final room = _rooms[roomId];
        if (room == null) return;
        room.subscribed = true;
        unawaited(_catchUp(room));
      case RoomsStale(roomId: null):
        for (final room in _rooms.values) {
          room.becomeStale();
        }
      case RoomsStale(:final roomId):
        _rooms[roomId]?.becomeStale();
    }
  }

  void _onFrame(WsFrame frame) {
    final room = _rooms[frame.d['room_id']];
    if (room == null) return;
    switch (frame.t) {
      case 'message.new' || 'message.translated' || 'message.polished':
        final json = frame.d['message'];
        if (json is! Map<String, Object?>) return;
        final message = _repository.decode(json);
        if (message == null || message.conversation.roomId != room.id) return;
        unawaited(_onMessage(room, message, isNew: frame.t == 'message.new'));
      case 'message.removed':
        final id = frame.d['message_id'];
        if (id is String) _store.remove(room.id, id).ignore();
    }
  }

  Future<void> _onMessage(
    _Room room,
    ChatMessage message, {
    required bool isNew,
  }) async {
    final inOrder = isNew && room.live;
    try {
      _announce(room, [message]);
      await _checked(
        room,
        () => isNew
            ? _store.upsert([message])
            : _store.applyEvent(message, overlap: _overlap),
      );
      // Not if the room went stale, or is catching up, in the meantime.
      if (!inOrder || !room.live) return;
      final newest = _max(room.sync.cursor, message.id);
      if (newest == room.sync.cursor) return;
      room.sync = RoomSync(
        synced: true,
        cursor: newest,
        baseline: room.sync.baseline,
      );
      await _checked(room, () => _store.saveSync(room.id, room.sync));
    } on _Dropped {
      // Nothing to do for a room the user has left.
    } on Object {
      // Not stored, so the cursor must not pass it.
      room.becomeStale();
    }
  }

  // --- catching up --------------------------------------------------------

  Future<AppFailure?> _catchUp(_Room room) {
    final running = room.running;
    if (running != null) {
      room.runAgain = true;
      return running;
    }
    return room.running = _runs(room);
  }

  Future<AppFailure?> _runs(_Room room) async {
    AppFailure? failure;
    do {
      room.runAgain = false;
      try {
        await _run(room);
        failure = null;
      } on _Dropped {
        return null;
      } on Object catch (e) {
        failure = AppFailure.from(e);
      }
    } while (room.runAgain && !_isGone(room));
    room.running = null;
    return failure;
  }

  Future<void> _run(_Room room) => _watchingArrivals(room, (arrived) async {
    final staleCount = room.staleCount;
    final subscribed = room.subscribed;
    room.live = false;

    final sync = await _checked(room, () => _store.sync(room.id));
    // What is here now and not in the answer does not exist any more.
    final known = await _checked(room, () => _store.newestId(room.id));
    final fetched = sync.synced
        ? await _fetchMissed(room, sync.cursor, known)
        : await _fetchNewest(room, known);

    final done = RoomSync(
      synced: true,
      cursor: _max(sync.cursor, fetched.newest),
      // A room reset after an unblock keeps its baseline: what was read
      // before must not count as new.
      baseline: sync.synced ? sync.baseline : sync.baseline ?? fetched.newest,
    );
    // At once, and only after every page: part of them would be a gap that
    // nothing fills, since the cursor and the unsettled messages are past it.
    await _apply(room, fetched.ranges, arrived: arrived, sync: done);
    room.sync = done;
    // Without a subscription from start to end, messages may have been
    // missed since the last page.
    room.live = subscribed && staleCount == room.staleCount;
  });

  /// Everything since [cursor], a little overlapping.
  Future<_Fetched> _fetchMissed(
    _Room room,
    String? cursor,
    String? known,
  ) async {
    var after = await _start(room, cursor);
    String? newest;
    final ranges = <ChatRange>[];
    while (true) {
      final page = await _checked(
        room,
        () => _repository.list(room.id, after: after, limit: _catchUpLimit),
      );
      final last = page.ids.lastOrNull;
      newest = _max(newest, last);
      ranges.add(
        ChatRange(
          messages: page.items,
          ids: {after, ...page.ids},
          from: after,
          to: page.hasMore ? last : _max(last, known),
        ),
      );
      if (!page.hasMore) return (newest: newest, ranges: ranges);
      after = _movedOn(last, (last?.compareTo(after) ?? 0) > 0);
    }
  }

  Future<String> _start(_Room room, String? cursor) async {
    if (cursor == null) return _beginning;
    final unsettled = await _checked(
      room,
      () => _store.oldestUnsettled(room.id, _clock().subtract(_unsettledFor)),
    );
    final start = uuidV7Floor(uuidV7Time(cursor).subtract(_overlap));
    if (unsettled == null) return start;
    final before = uuidV7Floor(
      uuidV7Time(unsettled).subtract(const Duration(milliseconds: 1)),
    );
    return before.compareTo(start) < 0 ? before : start;
  }

  /// The newest page of a room that was never synced. Messages may be in
  /// the store already (live ones, or the user's own): then it goes back as
  /// far as those, because [loadOlder] starts at the oldest one and would
  /// never see a gap behind it.
  Future<_Fetched> _fetchNewest(_Room room, String? known) async {
    final oldestKnown = await _checked(room, () => _store.oldestId(room.id));
    String? before;
    String? newest;
    final ranges = <ChatRange>[];
    while (true) {
      final page = await _checked(
        room,
        () => _repository.list(room.id, before: before, limit: _catchUpLimit),
      );
      newest ??= page.ids.lastOrNull;
      final first = page.ids.firstOrNull;
      ranges.add(
        ChatRange(
          messages: page.items,
          ids: {...page.ids, ?before},
          from: page.hasMore ? first : '',
          to: before ?? _max(newest, known),
        ),
      );
      if (!page.hasMore) break;
      final next = _movedOn(
        first,
        before == null || (first?.compareTo(before) ?? 0) < 0,
      );
      before = next;
      if (oldestKnown == null || next.compareTo(oldestKnown) <= 0) break;
    }
    return (newest: newest, ranges: ranges);
  }

  /// The next page's cursor. A page without one would come back forever.
  static String _movedOn(String? id, bool further) {
    if (id == null || !further) throw const AppFailure(AppFailure.unknown);
    return id;
  }

  // --- plumbing -----------------------------------------------------------

  bool _isGone(_Room room) => _disposed || room.gone;

  void _check(_Room room) {
    if (_isGone(room)) throw const _Dropped();
  }

  /// Does [work] unless the room is gone; whatever comes of it is dropped
  /// if it is gone by then.
  Future<T> _checked<T>(_Room room, Future<T> Function() work) async {
    _check(room);
    try {
      final result = await work();
      _check(room);
      return result;
    } on Object {
      _check(room);
      rethrow;
    }
  }

  /// [arrived] is the caller's own set: its pages are no arrivals to it.
  Future<void> _apply(
    _Room room,
    List<ChatRange> ranges, {
    Set<String> arrived = const {},
    Conversation? conversation,
    bool reachedStart = false,
    RoomSync? sync,
  }) {
    for (final range in ranges) {
      _announce(room, range.messages, except: arrived);
    }
    return _checked(
      room,
      () => _store.apply(
        room.id,
        ranges,
        arrived: arrived,
        conversation: conversation,
        reachedStart: reachedStart,
        sync: sync,
      ),
    );
  }

  void _announce(
    _Room room,
    List<ChatMessage> messages, {
    Set<String>? except,
  }) {
    for (final arrived in room.arrivals) {
      if (identical(arrived, except)) continue;
      arrived.addAll([for (final m in messages) m.id]);
    }
  }

  Future<T> _watchingArrivals<T>(
    _Room room,
    Future<T> Function(Set<String> arrived) body,
  ) async {
    final arrived = <String>{};
    room.arrivals.add(arrived);
    try {
      return await body(arrived);
    } finally {
      room.arrivals.remove(arrived);
    }
  }

  /// Runs [body] for the room of [c]. Throws [AppFailure] only; completes
  /// with [dropped] when the result is of no use any more.
  Future<T> _forRoom<T>(
    Conversation c,
    T dropped,
    Future<T> Function(_Room room) body,
  ) async {
    if (_disposed) return dropped;
    final room = _rooms[c.roomId];
    // What the server would say.
    if (room == null) throw const AppFailure('ROOM_NOT_FOUND');
    try {
      return await body(room);
    } on _Dropped {
      return dropped;
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }

  static String? _max(String? a, String? b) {
    if (a == null || b == null) return a ?? b;
    return a.compareTo(b) >= 0 ? a : b;
  }
}

/// The signed-in user's [ChatSync]; `null` unless the session is ready.
/// `PetBridgeApp` keeps it alive, and with it the chat store.
final chatSyncProvider = Provider<ChatSync?>((ref) {
  final userId = ref.watch(readyUserIdProvider);
  final store = ref.watch(chatStoreProvider);
  final repository = ref.watch(chatRepositoryProvider);
  final coordinator = ref.watch(realtimeCoordinatorProvider);
  if (userId == null || store == null || repository == null) return null;
  final sync = ChatSync(
    store: store,
    repository: repository,
    signals: coordinator.chatSignals,
    clock: ref.watch(clockProvider),
  );
  ref
    ..onDispose(sync.dispose)
    ..listen(roomsProvider, (_, rooms) {
      // Only settled lists of this user: what is not listed gets deleted.
      // So do not rely on when Riverpod disposes a listener on logout.
      if (rooms is! AsyncData<List<Room>> || rooms.isLoading) return;
      if (ref.read(readyUserIdProvider) != userId) return;
      sync.setRooms({for (final r in rooms.value) r.id});
    }, fireImmediately: true);
  return sync;
});
