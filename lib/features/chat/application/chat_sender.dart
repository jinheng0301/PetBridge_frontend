import 'dart:async';
import 'dart:collection';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/core/db/uuid_v7.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/data/chat_repository.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';

/// Something to tell the user in passing.
enum SendNotice {
  /// Sent, but without the polish that was asked for.
  polishUsedUp,
  rateLimited,

  /// No more notices in this room today.
  noticeDaily,
}

/// Whether the user may send [item] again.
bool canRetry(OutboxItem item) =>
    item.state == OutboxState.failed && !_final.contains(item.errorCode);

const _roomNotFound = 'ROOM_NOT_FOUND';

/// Sending it again would not help.
const Set<String> _final = {
  'AGE_RESTRICTED',
  'VALIDATION_FAILED',
  _roomNotFound,
};

/// Sends messages through the [ChatStore]'s outbox (spec 6.8): stored
/// first, then sent one at a time per conversation. What fails stays in the
/// outbox, under the same id, until the user retries or discards it.
class ChatSender {
  new({
    required this._store,
    required this._repository,
    required this._clock,
    required this._onRoomNotFound,
  }) {
    _started = _settleLeftovers();
  }

  /// In runes, without the blanks around the text.
  static const maxLength = 500;

  final ChatStore _store;
  final ChatRepository _repository;
  final DateTime Function() _clock;

  /// The server says that the user is not in the room of a message.
  final void Function() _onRoomNotFound;

  final _notices = StreamController<SendNotice>.broadcast();
  final _queues = <Conversation, Queue<OutboxItem>>{};

  /// The ids of what is to be sent and has not gone out yet.
  final _waiting = <String>{};

  /// So that nothing new is taken for a leftover.
  late final Future<void> _started;
  bool _disposed = false;

  /// Completes when the sender is disposed.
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

  /// Sends an item again, after everything that is already waiting. Does
  /// nothing unless [canRetry].
  Future<void> retry(String clientMsgId) async {
    if (_disposed || !_waiting.add(clientMsgId)) return;
    var queued = false;
    try {
      await _started;
      final item = await _store.outboxItem(clientMsgId);
      if (item == null || !canRetry(item) || !_waits(clientMsgId)) return;
      final again = _with(item, OutboxState.queued);
      await _store.updateOutbox(again);
      _enqueue(again);
      queued = true;
    } on Object {
      // Still shown as failed.
    } finally {
      if (!queued) _waiting.remove(clientMsgId);
    }
  }

  /// Deletes an item. One that is already on its way may still arrive.
  Future<void> discard(String clientMsgId) async {
    if (_disposed) return;
    _waiting.remove(clientMsgId);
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
    unawaited(_notices.close());
  }

  /// What an earlier run left unsent is not sent by itself: it fails, and
  /// the user can retry it.
  Future<void> _settleLeftovers() async {
    try {
      for (final item in await _store.outbox()) {
        if (_disposed) return;
        if (item.state != OutboxState.queued &&
            item.state != OutboxState.sending) {
          continue;
        }
        await _store.updateOutbox(
          _with(item, OutboxState.failed, errorCode: AppFailure.network),
        );
      }
    } on Object {
      // The next start tries again.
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
      try {
        await _send(item);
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
  }

  Future<void> _send(OutboxItem item) async {
    if (!await _begin(item)) return;
    final ChatMessage message;
    try {
      message = await _repository.send(item);
    } on Object catch (e) {
      if (!_disposed) await _onFailure(item, AppFailure.from(e));
      return;
    }
    if (_disposed) return;
    if (item.polish && !message.polishRequested) {
      _notices.add(SendNotice.polishUsedUp);
    }
    // If it is gone by now the echo has brought the message, or nobody wants
    // it any more.
    if (await _isGone(item) || _disposed) return;
    await _store.upsert([message]);
  }

  /// Marks [item] as being sent. False if it is not to be sent any more.
  Future<bool> _begin(OutboxItem item) async {
    final id = item.clientMsgId;
    try {
      if (!_waits(id) || await _isGone(item) || !_waits(id)) return false;
      await _store.updateOutbox(_with(item, OutboxState.sending));
      return _waits(id);
    } finally {
      // Not later: once it has failed it may be retried.
      _waiting.remove(id);
    }
  }

  /// Discarded, echoed, or of a room the user has left.
  Future<bool> _isGone(OutboxItem item) async =>
      await _store.outboxItem(item.clientMsgId) == null;

  Future<void> _onFailure(OutboxItem item, AppFailure failure) async {
    final reason = failure.details['reason'];
    try {
      await _store.updateOutbox(
        _with(
          item,
          failure.code == 'CONTENT_BLOCKED'
              ? OutboxState.blocked
              : OutboxState.failed,
          errorCode: failure.code,
          errorReason: reason is String ? reason : null,
        ),
      );
    } finally {
      if (!_disposed) {
        switch (failure.code) {
          case 'RATE_LIMITED':
            _notices.add(
              reason == 'notice_daily'
                  ? SendNotice.noticeDaily
                  : SendNotice.rateLimited,
            );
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
  attempts: item.attempts,
  errorCode: errorCode,
  errorReason: errorReason,
);

/// The signed-in user's [ChatSender]; `null` unless the session is ready.
/// `PetBridgeApp` keeps it alive.
final chatSenderProvider = Provider<ChatSender?>((ref) {
  final store = ref.watch(chatStoreProvider);
  final repository = ref.watch(chatRepositoryProvider);
  if (store == null || repository == null) return null;
  final sender = ChatSender(
    store: store,
    repository: repository,
    clock: ref.watch(clockProvider),
    // Chat data of a room that is not listed any more gets deleted.
    onRoomNotFound: () => ref.read(roomsProvider.notifier).refresh().ignore(),
  );
  ref.onDispose(sender.dispose);
  return sender;
});
