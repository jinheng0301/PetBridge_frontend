import 'dart:async';
import 'dart:collection';

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/core/analytics/analytics.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/core/db/uuid_v7.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/data/chat_repository.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';

/// Something to tell the user in passing.
enum SendNotice {
  /// Sent, but without the polish that was asked for.
  polishUsedUp,
  rateLimited,

  /// No more notices in this room today.
  noticeDaily,

  /// No more replies in this room today (notice replies spec 5.2).
  replyDaily,
}

/// Whether the user may send [item] again.
bool canRetry(OutboxItem item) =>
    item.state == OutboxState.failed && !_final.contains(item.errorCode);

/// Whether trying again later may work: no connection, the server briefly
/// not ready, or a server error.
bool isTransient(AppFailure failure) =>
    failure.code == AppFailure.network ||
    failure.code == 'NOT_READY' ||
    (failure.status ?? 0) >= 500;

/// Transient failures after which an item is given up.
const _maxAttempts = 3;

/// How long an item may wait to be sent by itself.
const _maxWait = Duration(hours: 24);

/// Why an item that waited too long failed.
const _expired = 'expired';

const _roomNotFound = 'ROOM_NOT_FOUND';

/// Sending it again would not help.
const Set<String> _final = {
  'AGE_RESTRICTED',
  'VALIDATION_FAILED',
  // The notice a reply was for is gone.
  'MESSAGE_NOT_FOUND',
  _roomNotFound,
};

/// Sends messages through the [ChatStore]'s outbox (spec 6.8): stored
/// first, then sent one at a time per conversation. What fails stays in the
/// outbox, under the same id, until the user retries or discards it. What
/// fails for want of a connection waits, queued, and goes out again (in
/// order) when a room has synced, when the app is resumed and at start;
/// after three such failures, or 24 hours, it fails.
class ChatSender {
  new({
    required this._store,
    required this._repository,
    required this._clock,
    required this._onRoomNotFound,
    this._onSent,
    Stream<ChatSignal>? signals,
  }) {
    _started = _start();
    _signals = signals?.listen((signal) {
      if (signal is RoomSynced) unawaited(_flush(roomId: signal.roomId));
    });
  }

  /// In runes, without the blanks around the text.
  static const maxLength = 500;

  final ChatStore _store;
  final ChatRepository _repository;
  final DateTime Function() _clock;

  /// The server says that the user is not in the room of a message.
  final void Function() _onRoomNotFound;

  /// The server took [OutboxItem] (once per message, however many tries).
  final void Function(OutboxItem item)? _onSent;

  final _notices = StreamController<SendNotice>.broadcast();
  final _queues = <Conversation, Queue<OutboxItem>>{};
  StreamSubscription<ChatSignal>? _signals;

  /// Conversations whose last request failed for want of a connection: the
  /// rest of what they hold waits for the next trigger.
  final _stalled = <Conversation>{};

  /// Counts the triggers of each conversation that is being sent, so that
  /// one that comes while a request is failing is not lost.
  final _triggers = <Conversation, int>{};

  /// Items a flush started by a new user send took up: should they fail for
  /// want of a connection, that is no attempt (spec 6.8).
  final _free = <String>{};

  /// Items the user retried: they do not expire for the rest of this run.
  final _retried = <String>{};

  /// The ids of what is to be sent and has not gone out yet.
  final _waiting = <String>{};

  /// So that nothing new is taken for a leftover.
  late final Future<void> _started;
  bool _disposed = false;

  /// Things to tell the user; closed when the sender is disposed.
  Stream<SendNotice> get notices => _notices.stream;

  /// Stores [text], trimmed, to be sent. Does nothing if it is empty or too
  /// long. Throws [AppFailure] if it could not be stored, also once the
  /// sender is disposed; what happens to it from then on shows in the store.
  Future<void> sendText(
    Conversation c,
    String text, {
    bool polish = false,
  }) async {
    final body = text.trim();
    if (body.isEmpty || body.runes.length > maxLength) return;
    await _add(c, MessageKind.text, text: body, polish: polish);
  }

  /// Like [sendText]. The server goes by [phraseId]; [localText] is shown
  /// until it has answered.
  Future<void> sendPhrase(Conversation c, String phraseId, String localText) =>
      _add(c, MessageKind.phrase, text: localText, phraseId: phraseId);

  /// Takes what is queued into the queues, in order, unless it is already on
  /// its way. Completes once that is done, not once the requests are.
  Future<void> flush() => _flush();

  /// Sends an item again, after everything that is already waiting. Does
  /// nothing unless [canRetry]. Starts over with its attempts.
  Future<void> retry(String clientMsgId) async {
    if (_disposed || !_waiting.add(clientMsgId)) return;
    var queued = false;
    try {
      await _started;
      final item = await _store.outboxItem(clientMsgId);
      if (item == null || !canRetry(item) || !_waits(clientMsgId)) return;
      final again = _with(item, OutboxState.queued, attempts: 0);
      _retried.add(clientMsgId);
      await _store.updateOutbox(again);
      // What a lost connection held back goes first.
      if (_stalled.contains(again.conversation)) {
        await _flushNow(conversation: again.conversation);
      }
      if (!_waits(clientMsgId)) return;
      _enqueue(again);
      queued = true;
    } on Object {
      // Whatever was stored stays as it is; the next trigger sends it.
    } finally {
      if (!queued) {
        _waiting.remove(clientMsgId);
        _retried.remove(clientMsgId);
      }
    }
  }

  /// Deletes an item. One that is already on its way may still arrive.
  Future<void> discard(String clientMsgId) async {
    if (_disposed) return;
    _waiting.remove(clientMsgId);
    _retried.remove(clientMsgId);
    _free.remove(clientMsgId);
    try {
      await _store.removeOutbox(clientMsgId);
    } on Object {
      // Still shown.
    }
  }

  /// Results of running requests are dropped from here on.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    unawaited(_signals?.cancel());
    unawaited(_notices.close());
  }

  /// What an earlier run left in the queue goes out now; what it was
  /// sending has nothing in flight any more. (`ChatStore.open` does the
  /// same, but the store may have been opened before this sender is made.)
  Future<void> _start() async {
    try {
      for (final item in await _store.outbox()) {
        if (_disposed) return;
        if (item.state == OutboxState.sending) {
          await _store.updateOutbox(_with(item, OutboxState.queued));
        }
      }
      await _flushNow();
    } on Object {
      // The next trigger tries again.
    }
  }

  Future<void> _flush({String? roomId}) async {
    if (_disposed) return;
    await _started;
    try {
      await _flushNow(roomId: roomId);
    } on Object {
      // The next trigger tries again.
    }
  }

  /// Takes what is queued (of [roomId] or [conversation], if given) into
  /// the queues, in order. What waited too long fails instead.
  ///
  /// With [free], what is taken up does not lose an attempt should it fail
  /// for want of a connection.
  Future<void> _flushNow({
    String? roomId,
    Conversation? conversation,
    bool free = false,
  }) async {
    if (_disposed) return;
    bool wanted(Conversation c) =>
        (roomId == null || c.roomId == roomId) &&
        (conversation == null || c == conversation);
    for (final c in _queues.keys.where(wanted)) {
      _triggers[c] = (_triggers[c] ?? 0) + 1;
    }
    _stalled.removeWhere(wanted);
    for (final item in await _store.outbox()) {
      if (_disposed) return;
      if (item.state != OutboxState.queued || !wanted(item.conversation)) {
        continue;
      }
      // The list is older than a failure that has stalled it since.
      if (_stalled.contains(item.conversation)) continue;
      final id = item.clientMsgId;
      // Already on its way, or about to be.
      if (!_waiting.add(id)) continue;
      if (free) _free.add(id);
      if (!_retried.contains(id) &&
          _clock().difference(item.createdAt) > _maxWait) {
        try {
          await _store.updateOutbox(
            _with(
              item,
              OutboxState.failed,
              errorCode: AppFailure.network,
              errorReason: _expired,
            ),
          );
        } finally {
          _waiting.remove(id);
          _free.remove(id);
        }
        continue;
      }
      _enqueue(item);
    }
  }

  Future<void> _add(
    Conversation c,
    MessageKind kind, {
    required String text,
    String? phraseId,
    bool polish = false,
  }) async {
    await _started;
    // The caller keeps the text.
    if (_disposed) throw const AppFailure(AppFailure.unknown);
    final item = OutboxItem(
      clientMsgId: newClientMsgId(),
      conversation: c,
      kind: kind,
      text: text,
      phraseId: phraseId,
      polish: polish,
      createdAt: _clock(),
      state: OutboxState.queued,
      attempts: 0,
    );
    _waiting.add(item.clientMsgId);
    try {
      await _store.addOutbox(item);
    } on Object catch (e) {
      _waiting.remove(item.clientMsgId);
      throw AppFailure.from(e);
    }
    try {
      // A message written is a trigger too; what waits goes first.
      await _flushNow(conversation: c, free: true);
    } on Object {
      // The older ones may not have gone out: it stays queued, behind them.
      _waiting.remove(item.clientMsgId);
      return;
    }
    if (!_waits(item.clientMsgId)) return;
    _enqueue(item);
  }

  // --- the queues ---------------------------------------------------------

  bool _waits(String clientMsgId) =>
      !_disposed && _waiting.contains(clientMsgId);

  void _enqueue(OutboxItem item) {
    final c = item.conversation;
    final running = _queues[c];
    if (running != null) {
      running.add(item);
      return;
    }
    final queue = _queues[c] = Queue.of([item]);
    unawaited(_drain(c, queue));
  }

  Future<void> _drain(Conversation c, Queue<OutboxItem> queue) async {
    while (queue.isNotEmpty) {
      final item = queue.removeFirst();
      final triggers = _triggers[c];
      try {
        if (!await _send(item)) {
          // Offline, so the rest would fail too: they keep their place.
          for (final rest in queue) {
            _waiting.remove(rest.clientMsgId);
            _free.remove(rest.clientMsgId);
          }
          queue.clear();
          if (triggers == _triggers[c]) {
            _stalled.add(c);
          } else {
            // A trigger came while the request was failing.
            await _flushNow(conversation: c);
          }
        }
      } on Object {
        // The store failed, so nobody knows how far the item got.
        if (!_disposed) {
          _store
              .updateOutbox(
                _with(item, OutboxState.failed, errorCode: AppFailure.unknown),
              )
              .ignore();
        }
      }
    }
    _queues.remove(c);
    _triggers.remove(c);
  }

  /// False if the next ones are to wait: the item failed for want of a
  /// connection.
  Future<bool> _send(OutboxItem queued) async {
    final free = _free.remove(queued.clientMsgId);
    final item = await _begin(queued);
    if (item == null) return true;
    final ChatMessage message;
    try {
      message = await _repository.send(item);
    } on Object catch (e) {
      final failure = AppFailure.from(e);
      // Before the store is written, so nothing slips in front.
      if (isTransient(failure) || _endsSession(failure)) {
        _stalled.add(item.conversation);
      }
      if (!_disposed) await _onFailure(item, failure, free: free);
      return !isTransient(failure) && !_endsSession(failure);
    }
    _retried.remove(item.clientMsgId);
    try {
      _onSent?.call(item);
    } on Object {
      // Analytics only: the message is sent and must still be stored.
    }
    if (_disposed) return true;
    if (item.polish && !message.polishRequested) {
      _notices.add(SendNotice.polishUsedUp);
    }
    // If it is gone by now the echo has brought the message, or nobody wants
    // it any more.
    if (await _isGone(item) || _disposed) return true;
    await _store.upsert([message]);
    return true;
  }

  /// Marks [item] as being sent and returns it as stored. Null if it is not
  /// to be sent any more: gone, or not queued.
  Future<OutboxItem?> _begin(OutboxItem item) async {
    final id = item.clientMsgId;
    try {
      if (!_waits(id)) return null;
      final stored = await _store.outboxItem(id);
      // The item may have moved on since the list it came from.
      if (stored == null ||
          stored.state != OutboxState.queued ||
          _stalled.contains(stored.conversation) ||
          !_waits(id)) {
        return null;
      }
      final sending = _with(stored, OutboxState.sending);
      await _store.updateOutbox(sending);
      return _waits(id) ? sending : null;
    } finally {
      // Not later: once it has failed it may be retried.
      _waiting.remove(id);
    }
  }

  /// Discarded, echoed, or of a room the user has left.
  Future<bool> _isGone(OutboxItem item) async =>
      await _store.outboxItem(item.clientMsgId) == null;

  /// The session ended: nothing can be sent until the next sign-in.
  bool _endsSession(AppFailure failure) =>
      failure.code == AppFailure.unauthorized;

  Future<void> _onFailure(
    OutboxItem item,
    AppFailure failure, {
    required bool free,
  }) async {
    final reason = failure.details['reason'];
    // Kept for the next sign-in of the same user, without losing an attempt
    // (spec 6.8).
    final kept = _endsSession(failure);
    final transient = isTransient(failure);
    final counted = transient && !free;
    final attempts = counted ? item.attempts + 1 : item.attempts;
    final waits = kept || (transient && (free || attempts < _maxAttempts));
    if (!waits) _retried.remove(item.clientMsgId);
    try {
      await _store.updateOutbox(
        waits
            // Shown as waiting; goes out again at the next trigger.
            ? _with(item, OutboxState.queued, attempts: attempts)
            : _with(
                item,
                failure.code == 'CONTENT_BLOCKED'
                    ? OutboxState.blocked
                    : OutboxState.failed,
                attempts: attempts,
                errorCode: failure.code,
                errorReason: reason is String ? reason : null,
              ),
      );
    } finally {
      if (!_disposed) {
        switch (failure.code) {
          case 'RATE_LIMITED':
            _notices.add(switch (reason) {
              'notice_daily' => SendNotice.noticeDaily,
              'reply_daily' => SendNotice.replyDaily,
              _ => SendNotice.rateLimited,
            });
          case _roomNotFound:
            _onRoomNotFound();
        }
      }
    }
  }
}

/// [item] in another state; its error is replaced.
OutboxItem _with(
  OutboxItem item,
  OutboxState state, {
  int? attempts,
  String? errorCode,
  String? errorReason,
}) => OutboxItem(
  clientMsgId: item.clientMsgId,
  conversation: item.conversation,
  kind: item.kind,
  text: item.text,
  phraseId: item.phraseId,
  polish: item.polish,
  createdAt: item.createdAt,
  state: state,
  attempts: attempts ?? item.attempts,
  errorCode: errorCode,
  errorReason: errorReason,
);

/// The signed-in user's [ChatSender]; `null` unless the session is ready.
/// `PetBridgeApp` keeps it alive.
/// The `message_sent` event for a message the server took (F6 spec 6.4).
AnalyticsEvent messageSentEvent(OutboxItem item) => AnalyticsEvent.messageSent(
  kind: item.conversation is NoticeConversation ? 'notice' : 'dm',
  polished: item.polish,
  phrase: item.phraseId != null,
);

final chatSenderProvider = Provider<ChatSender?>((ref) {
  final store = ref.watch(chatStoreProvider);
  final repository = ref.watch(chatRepositoryProvider);
  if (store == null || repository == null) return null;
  final analytics = ref.watch(analyticsProvider);
  final sender = ChatSender(
    store: store,
    repository: repository,
    clock: ref.watch(clockProvider),
    signals: ref.watch(realtimeCoordinatorProvider).chatSignals,
    // Chat data of a room that is not listed any more gets deleted.
    onRoomNotFound: () => ref.read(roomsProvider.notifier).refresh().ignore(),
    onSent: (item) => analytics.log(messageSentEvent(item)),
  );
  final lifecycle = AppLifecycleListener(
    onResume: () => unawaited(sender.flush()),
  );
  ref.onDispose(() {
    lifecycle.dispose();
    sender.dispose();
  });
  return sender;
});
