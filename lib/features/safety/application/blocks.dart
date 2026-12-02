import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderFamily;
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/chat/application/chat_sync.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';
import 'package:petbridge/features/safety/data/safety_repository.dart';

export 'package:petbridge/features/safety/data/safety_repository.dart'
    show BlockedPerson;

/// What blocking and unblocking do to local chat data.
typedef BlockEffects = ({
  /// Deletes everything the person sent.
  Future<void> Function(String userId) dropMessages,

  /// Fetches again what the person sent before they were blocked.
  Future<void> Function(String userId) restoreHistory,
});

/// The chat store and sync of the signed-in user. Tests override it.
final blockEffectsProvider = Provider<BlockEffects>(
  (ref) => (
    dropMessages: (userId) async {
      await ref.read(chatStoreProvider)?.removeFromSender(userId);
    },
    restoreHistory: (userId) async {
      final sync = ref.read(chatSyncProvider);
      final rooms = ref.read(roomsProvider).value ?? const [];
      if (sync == null) return;
      await Future.wait([
        for (final room in rooms)
          if (room.members.any((m) => m.userId == userId))
            sync.forgetPeer(room.id, userId),
      ]);
    },
  ),
);

/// Who the user blocked, as the server says (`GET /blocks`, newest first).
/// Empty unless the session is ready; reloads for a new user.
class Blocks extends AsyncNotifier<List<BlockedPerson>> {
  SafetyRepository get _repo => ref.read(safetyRepositoryProvider);

  @override
  Future<List<BlockedPerson>> build() async {
    final userId = ref.watch(readyUserIdProvider);
    if (userId == null) return const [];
    final list = await _repo.listBlocks();
    _dropAll(list);
    return list;
  }

  /// Someone blocked on another device: what they sent goes from here too.
  /// Deleting is idempotent, so doing it on every load is harmless.
  void _dropAll(List<BlockedPerson> list) {
    final drop = ref.read(blockEffectsProvider).dropMessages;
    for (final b in list) {
      unawaited(drop(b.userId).catchError((Object _) {}));
    }
  }

  /// Loads the list again. Throws [AppFailure] and keeps the old list.
  Future<void> refresh() async {
    final list = await _repo.listBlocks();
    state = AsyncData(list);
    _dropAll(list);
  }

  /// [refresh] whose failure leaves the error for [reloadIfFailed].
  Future<void> _refreshQuietly() async {
    try {
      await refresh();
    } on AppFailure catch (f, st) {
      state = AsyncError(f, st);
    }
  }

  /// Loads again when the last load failed (no automatic retry): called on
  /// app resume and when a DM or the settings page opens.
  void reloadIfFailed() {
    if (state.hasError && !state.isLoading) ref.invalidateSelf();
  }

  /// Blocks [userId], then deletes what they sent from this device.
  /// [nickname] and [petType] fill the list until the next load. Throws
  /// [AppFailure] and changes nothing when the server refuses.
  Future<void> block(String userId, {String? nickname, String? petType}) async {
    await _repo.block(userId);
    if (!state.hasValue || state.hasError) {
      // Never build on a list that failed to load: fetch the real one.
      await ref.read(blockEffectsProvider).dropMessages(userId);
      await _refreshQuietly();
      return;
    }
    final now = ref.read(clockProvider)();
    state = AsyncData([
      BlockedPerson(
        userId: userId,
        nickname: nickname,
        petType: petType,
        blockedAt: now,
      ),
      for (final b in state.value ?? const <BlockedPerson>[])
        if (b.userId != userId) b,
    ]);
    await ref.read(blockEffectsProvider).dropMessages(userId);
  }

  /// Unblocks [userId] and fetches their earlier messages again. Throws
  /// [AppFailure] and changes nothing when the server refuses.
  Future<void> unblock(String userId) async {
    await _repo.unblock(userId);
    if (!state.hasValue || state.hasError) {
      unawaited(ref.read(blockEffectsProvider).restoreHistory(userId));
      await _refreshQuietly();
      return;
    }
    state = AsyncData([
      for (final b in state.value ?? const <BlockedPerson>[])
        if (b.userId != userId) b,
    ]);
    unawaited(ref.read(blockEffectsProvider).restoreHistory(userId));
  }
}

/// No automatic retry: a failed load counts as nobody blocked, and the
/// settings page or the next DM loads again.
final blocksProvider = AsyncNotifierProvider<Blocks, List<BlockedPerson>>(
  Blocks.new,
  retry: (_, _) => null,
);

/// Whether the user blocked `userId`; `false` while the list loads or when
/// it could not be loaded, so nothing is held back by mistake.
final ProviderFamily<bool, String> isBlockedProvider = Provider.family(
  (ref, userId) =>
      ref.watch(blocksProvider).value?.any((b) => b.userId == userId) ?? false,
);
