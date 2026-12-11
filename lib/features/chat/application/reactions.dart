import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show NotifierProviderFamily;
import 'package:petbridge/core/realtime/ws_frame.dart';
import 'package:petbridge/features/chat/data/reaction_repository.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';

/// The six reactions, by the name the server knows them by, in the order
/// they are shown (notice replies spec 5.4).
const reactionEmojis = {
  'thumbs_up': '👍',
  'heart': '❤️',
  'joy': '😂',
  'wow': '😮',
  'sad': '😢',
  'pray': '🙏',
};

/// How many people put [emoji] on a notice, and whether the user is one.
@immutable
class Reaction {
  const new(this.emoji, this.count, {this.mine = false});

  final String emoji;
  final int count;
  final bool mine;

  @override
  bool operator ==(Object other) =>
      other is Reaction &&
      other.emoji == emoji &&
      other.count == count &&
      other.mine == mine;

  @override
  int get hashCode => Object.hash(emoji, count, mine);

  @override
  String toString() => 'Reaction($emoji, $count, mine: $mine)';
}

/// The socket's frames; empty without one.
final realtimeFramesProvider = Provider<Stream<WsFrame>>(
  (ref) => ref.watch(wsClientProvider)?.frames ?? const Stream.empty(),
);

/// Reactions of a room's notices, by notice id: loaded for the notices on
/// screen, kept live by `notice.reaction`, and loaded again after a
/// `room.snapshot` (events missed while away are not replayed).
final NotifierProviderFamily<
  ReactionsController,
  Map<String, List<Reaction>>,
  String
>
reactionsProvider = NotifierProvider.autoDispose.family(
  ReactionsController.new,
);

class ReactionsController extends Notifier<Map<String, List<Reaction>>> {
  new(this.roomId);

  final String roomId;

  /// Every id loaded, so a reload covers them.
  final _known = <String>{};

  /// Ids asked for by [request] and not sent yet.
  final _pending = <String>{};
  bool _flushing = false;

  /// Asks for [id]'s counts. Cards asking in the same frame share one
  /// request (notice replies spec 5.4); a failed one is asked again on the
  /// next request.
  void request(String id) {
    if (_known.contains(id)) return;
    _pending.add(id);
    if (_flushing) return;
    _flushing = true;
    scheduleMicrotask(() async {
      _flushing = false;
      final ids = _pending.toList();
      _pending.clear();
      try {
        await load(ids);
      } on Object {
        // Shown without counts; asked again when a card asks.
      }
    });
  }

  @override
  Map<String, List<Reaction>> build() {
    final sub = ref.watch(realtimeFramesProvider).listen(_onFrame);
    ref.onDispose(sub.cancel);
    return const {};
  }

  /// Loads [ids] that are not loaded yet (all of them with [again]).
  Future<void> load(Iterable<String> ids, {bool again = false}) async {
    final want = [
      for (final id in ids)
        if (again || !_known.contains(id)) id,
    ];
    if (want.isEmpty) return;
    final got = await ref.read(reactionRepositoryProvider).counts(roomId, want);
    if (!ref.mounted) return;
    _known.addAll(want);
    state = {...state, for (final id in want) id: got[id] ?? const []};
  }

  /// Adds the user's [emoji] to [messageId], or takes it off. Shown at once;
  /// undone and rethrown when the server refuses.
  Future<void> toggle(String messageId, String emoji) async {
    final before = state;
    final on = !(state[messageId] ?? const []).any(
      (r) => r.emoji == emoji && r.mine,
    );
    state = {
      ...state,
      messageId: _change(state[messageId], emoji, on ? 1 : -1, mine: on),
    };
    try {
      await ref
          .read(reactionRepositoryProvider)
          .set(roomId, messageId, emoji, on);
    } on Object {
      if (ref.mounted) state = before;
      rethrow;
    }
  }

  void _onFrame(WsFrame f) {
    if (f.d['room_id'] != roomId) return;
    switch (f.t) {
      case 'room.snapshot':
        if (_known.isNotEmpty) unawaited(load(_known.toList(), again: true));
      case 'notice.reaction':
        final (id, emoji, user, op) = (
          f.d['message_id'],
          f.d['emoji'],
          f.d['user_id'],
          f.d['op'],
        );
        if (id is! String || emoji is! String || user is! String) return;
        final add = op == 'add';
        final list = state[id] ?? const [];
        if (user == ref.read(readyUserIdProvider)) {
          // The echo of the user's own tap, or a tap on another device.
          final mine = list.any((r) => r.emoji == emoji && r.mine);
          if (mine == add) return;
          state = {...state, id: _change(list, emoji, add ? 1 : -1, mine: add)};
        } else {
          state = {...state, id: _change(list, emoji, add ? 1 : -1)};
        }
    }
  }
}

/// [list] with [emoji]'s count moved by [by] (and the user's own mark set to
/// [mine] when given); zero counts dropped; in the fixed order.
List<Reaction> _change(
  List<Reaction>? list,
  String emoji,
  int by, {
  bool? mine,
}) {
  final byEmoji = {for (final r in list ?? const <Reaction>[]) r.emoji: r};
  final old = byEmoji[emoji];
  final count = (old?.count ?? 0) + by;
  if (count <= 0) {
    byEmoji.remove(emoji);
  } else {
    byEmoji[emoji] = Reaction(emoji, count, mine: mine ?? old?.mine ?? false);
  }
  return [for (final e in reactionEmojis.keys) ?byEmoji[e]];
}
