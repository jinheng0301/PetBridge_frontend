import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show NotifierProviderFamily;
import 'package:petbridge/config/env.dart';
import 'package:petbridge/core/analytics/analytics.dart';
import 'package:petbridge/core/app_version.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/network/token_refresher.dart';
import 'package:petbridge/core/realtime/ws_client.dart';
import 'package:petbridge/core/realtime/ws_frame.dart';
import 'package:petbridge/core/realtime/ws_transport.dart';
import 'package:petbridge/core/upgrade_required.dart';
import 'package:petbridge/features/invite/application/codes_provider.dart';
import 'package:petbridge/features/room/application/celebration.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/room_live.dart';
import 'package:petbridge/features/room/application/room_reducer.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';

/// Makes the session's socket. Tests override it with a fake client.
final wsClientFactoryProvider = Provider<WsClient Function()>((ref) {
  final tokens = ref.watch(tokenRefresherProvider);
  final clock = ref.watch(clockProvider);
  final appVersion = ref.watch(appVersionProvider);
  final upgrade = ref.watch(upgradeRequiredProvider.notifier);
  return () => WsClient(
    transport: IoWsTransport(),
    url: Uri.parse(Env.wsUrl),
    tokens: tokens,
    clock: clock,
    appVersion: appVersion,
    onUpgradeRequired: upgrade.trigger,
  );
});

/// The realtime socket of the ready user, started at once; `null` without
/// one. A new user gets a new client; the old one is disposed, which also
/// covers a client that went idle because its session ended.
final wsClientProvider = Provider<WsClient?>((ref) {
  if (ref.watch(readyUserIdProvider) == null) return null;
  final client = ref.watch(wsClientFactoryProvider)()..start();
  ref.onDispose(() => unawaited(client.dispose()));
  return client;
});

/// The socket's server clock offsets, starting with the current one;
/// nothing without a socket. Tests override it.
final serverOffsetSourceProvider = Provider<Stream<Duration>>((ref) {
  final client = ref.watch(wsClientProvider);
  if (client == null) return const Stream.empty();
  return Stream.multi((out) {
    out.add(client.serverOffset);
    final sub = client.serverOffsets.listen(out.add);
    out.onCancel = sub.cancel;
  });
});

class _ServerOffset extends Notifier<Duration> {
  @override
  Duration build() {
    final sub = ref.watch(serverOffsetSourceProvider).listen((d) => state = d);
    ref.onDispose(sub.cancel);
    return Duration.zero;
  }
}

final _serverOffsetProvider = NotifierProvider<_ServerOffset, Duration>(
  _ServerOffset.new,
);

/// "Now" on the server's clock: [clockProvider] plus the offset from the
/// socket's `hello` (frontend TRD 11.5). Used for check-in expiries.
final serverClockProvider = Provider<DateTime Function()>((ref) {
  final clock = ref.watch(clockProvider);
  final offset = ref.watch(_serverOffsetProvider);
  return () => clock().add(offset);
});

/// A pet in a room was tapped: by someone else ([fromUserId] set, from a
/// `pet.action`), or by the user on this device ([fromUserId] `null`).
class PetAction {
  const new({required this.targetUserId, this.fromUserId});

  final String targetUserId;
  final String? fromUserId;
}

enum KickReason { kicked, dissolved, left }

/// The user is no longer in [roomId]: a `room.kicked`, or a joined room
/// gone from the list without one (removed while the app was paused).
class KickNotice {
  const new(this.roomId, this.reason);

  final String roomId;
  final KickReason reason;
}

/// What chat needs to know about the socket, in the order it happened.
sealed class ChatSignal {
  const new();
}

/// A `message.*` frame of a listed room.
final class ChatFrame extends ChatSignal {
  const new(this.frame);

  final WsFrame frame;
}

/// The room's snapshot arrived: from here on its frames come in, so what
/// was missed before can be fetched.
final class RoomSynced extends ChatSignal {
  const new(this.roomId);

  final String roomId;
}

/// Frames of [roomId] (`null`: of every room) may be missed from here on,
/// until the next [RoomSynced].
final class RoomsStale extends ChatSignal {
  const new(this.roomId);

  final String? roomId;
}

/// Rooms the user is leaving on this device (`RoomAdmin.leave`), so their
/// going away is not reported as a [KickNotice] (own rooms never are).
/// Reset per ready user; the coordinator takes an entry out once the room
/// has gone.
final expectedDeparturesProvider = Provider<Set<String>>((ref) {
  ref.watch(readyUserIdProvider);
  return <String>{};
});

/// Live state of one room, `null` until its snapshot arrives. Written only
/// by [RealtimeCoordinator]; reset when the ready user changes.
class RoomLiveNotifier extends Notifier<RoomLive?> {
  new(this.roomId);

  final String roomId;

  @override
  RoomLive? build() {
    ref.watch(readyUserIdProvider);
    return null;
  }

  // A method, not a setter: only the coordinator calls it.
  // ignore: use_setters_to_change_properties
  void set(RoomLive? live) => state = live;
}

final NotifierProviderFamily<RoomLiveNotifier, RoomLive?, String>
roomLiveProvider = NotifierProvider.family(RoomLiveNotifier.new);

/// Whether to show "reconnecting…": the socket has not been `ready` for
/// 3 s. Never while the app is in the background or the client has halted.
/// Written only by [RealtimeCoordinator].
class WsReconnecting extends Notifier<bool> {
  @override
  bool build() {
    ref.watch(wsClientProvider);
    return false;
  }

  // A method, not a setter: only the coordinator calls it.
  // ignore: use_setters_to_change_properties
  void set(bool reconnecting) => state = reconnecting;
}

final wsReconnectingProvider = NotifierProvider<WsReconnecting, bool>(
  WsReconnecting.new,
);

/// A frame about something that just happened in the room `roomId`.
typedef LiveRoomEvent = ({String roomId, WsFrame frame});

/// Keeps the socket subscribed to the user's rooms and routes its frames:
/// room state through [reduceRoom] into [roomLiveProvider], pet taps to
/// [petActions], `room.kicked` to [kicks], messages to [chatSignals]. Also
/// owns the app lifecycle for the socket: closed on `paused`, reconnected on
/// `resumed`.
class RealtimeCoordinator {
  new(this._ref, this._client) : _me = _ref.read(readyUserIdProvider) {
    final client = _client;
    if (client != null) {
      _subs
        ..add(client.states.listen(_onState))
        ..add(client.frames.listen(_onFrame));
      _wasReady = client.state == WsConnState.ready;
      if (!_wasReady) _startReconnectTimer();
    }
    _ref.listen(
      roomsProvider,
      (_, next) => _onRooms(next),
      fireImmediately: true,
    );
  }

  /// The server takes at most this many subscriptions per connection.
  static const _maxRooms = 2;

  /// Resubscribes to one room are at least this far apart (frontend TRD 9.2).
  static const _resubscribeGap = Duration(seconds: 1);
  static const _gapWait = Duration(seconds: 1);
  static const _retrySubAfter = Duration(seconds: 1);
  static const _roomsRefreshMerge = Duration(milliseconds: 500);
  static const _reconnectingAfter = Duration(seconds: 3);

  /// A tap on the same pet is sent at most once in this time…
  static const _sameTargetGap = Duration(milliseconds: 500);

  /// …and at most [_tapsPerWindow] taps go out in any [_tapWindow].
  static const _tapWindow = Duration(seconds: 1);
  static const _tapsPerWindow = 2;

  final Ref _ref;
  final WsClient? _client;
  final String? _me;
  final _subs = <StreamSubscription<Object?>>[];
  final _kicks = StreamController<KickNotice>.broadcast();
  final _petActions = <String, StreamController<PetAction>>{};
  final _celebrations = <String, StreamController<Celebration>>{};

  /// Rooms with an own check-in request in flight → unlocks seen over WS
  /// meanwhile, held so the check-in is celebrated before them.
  final _heldUnlocks = <String, List<String>>{};
  final _chatSignals = StreamController<ChatSignal>.broadcast();
  final _live = StreamController<LiveRoomEvent>.broadcast();

  /// Frames about something that just happened in a subscribed room
  /// (`member.joined`, `member.leaving`, `checkin.updated`, `message.new`),
  /// for the in-app banner. Never a snapshot: those restate the room.
  Stream<LiveRoomEvent> get liveEvents => _live.stream;

  final _widgetTouches = StreamController<String>.broadcast();

  /// Room ids of frames that change what the home screen widget shows
  /// (members, presence, letters). Never a snapshot.
  Stream<String> get widgetTouches => _widgetTouches.stream;

  /// The rooms to be subscribed: the listed ones, own room first.
  var _rooms = <String>[];

  /// Which of [_rooms] the user joined rather than owns.
  var _joined = <String>{};

  /// `room.sub` frame id → room, for `error.ref`.
  final _subRefs = <String, String>{};
  final _lastSubAt = <String, DateTime>{};
  final _resubTimers = <String, Timer>{};
  final _gapTimers = <String, Timer>{};

  /// Unlisted rooms already sent a `room.unsub`, so stray frames are not
  /// answered one by one.
  final _unsubscribed = <String>{};
  Timer? _roomsRefreshTimer;
  Timer? _reconnectTimer;
  bool _paused = false;
  bool _wasReady = false;

  final _lastTapAt = <String, DateTime>{};
  final _recentTaps = <DateTime>[];

  /// One-off pet actions in [roomId], for its scene to play.
  Stream<PetAction> petActions(String roomId) => _petActionsOf(roomId).stream;

  /// One-off check-in and unlock moments in [roomId], for its scene.
  Stream<Celebration> celebrations(String roomId) =>
      _celebrationsOf(roomId).stream;

  /// Merges the user's own check-in response into [roomId] (when its
  /// snapshot is in) and celebrates it: [SelfCheckedIn] unless `already`,
  /// then a [DecorUnlocked] for each decoration not seen before.
  void applyCheckin(String roomId, CheckinOutcome o) {
    final out = _celebrationsOf(roomId);
    final held = _heldUnlocks.remove(roomId) ?? const [];
    if (!o.already) out.add(SelfCheckedIn(o.energyGained, o.bonusGained));
    held.map(DecorUnlocked.new).forEach(out.add);
    final me = _me;
    _mergeAndCelebrate(roomId, (live) {
      var next = live;
      if (me != null) {
        next = mergeCheckin(
          next,
          userId: me,
          expiresAt: o.expiresAt,
          energyTotal: o.energyTotal,
          nextThreshold: o.nextThreshold,
        );
      }
      return mergeDecor(next, {for (final id in o.unlocked) id: o.expiresAt});
    });
  }

  /// An own check-in request for [roomId] starts: unlocks that arrive over
  /// the socket before its response are held for [applyCheckin], so the
  /// check-in plays before the unlock card (the server often sends
  /// `decor.unlocked` before the POST returns).
  void beginCheckin(String roomId) =>
      _heldUnlocks.putIfAbsent(roomId, () => []);

  /// The request ended without [applyCheckin] (it failed): releases what
  /// was held. Harmless after [applyCheckin].
  void endCheckin(String roomId) {
    final held = _heldUnlocks.remove(roomId);
    if (held == null) return;
    final out = _celebrationsOf(roomId);
    held.map(DecorUnlocked.new).forEach(out.add);
  }

  Stream<KickNotice> get kicks => _kicks.stream;

  Stream<ChatSignal> get chatSignals => _chatSignals.stream;

  /// Plays the tap locally at once, then sends `pet.tap` unless the target
  /// is the user's own pet, the room is not subscribed, or the throttle
  /// says no (Global Constraints). Returns whether it was sent.
  bool tapPet(String roomId, String targetUserId) {
    _petActionsOf(roomId).add(PetAction(targetUserId: targetUserId));
    _ref
        .read(analyticsProvider)
        .log(AnalyticsEvent.petTapped(own: targetUserId == _me));
    final client = _client;
    if (client == null || targetUserId == _me || !_rooms.contains(roomId)) {
      return false;
    }
    final now = _now();
    final key = '$roomId/$targetUserId';
    final last = _lastTapAt[key];
    if (last != null && now.difference(last) < _sameTargetGap) return false;
    _recentTaps.removeWhere((t) => now.difference(t) >= _tapWindow);
    if (_recentTaps.length >= _tapsPerWindow) return false;
    final sent = client.send('pet.tap', {
      'room_id': roomId,
      'target_user_id': targetUserId,
    });
    if (sent == null) return false;
    _lastTapAt[key] = now;
    _recentTaps.add(now);
    return true;
  }

  DateTime _now() => _ref.read(clockProvider)();

  StreamController<PetAction> _petActionsOf(String roomId) =>
      _petActions.putIfAbsent(roomId, StreamController.broadcast);

  StreamController<Celebration> _celebrationsOf(String roomId) =>
      _celebrations.putIfAbsent(roomId, StreamController.broadcast);

  /// Applies [merge] to the room's live state (nothing before its
  /// snapshot) and celebrates each decoration that was not there before.
  /// The one place both the REST response and the WS events dedupe.
  void _mergeAndCelebrate(String roomId, RoomLive Function(RoomLive) merge) {
    final live = _ref.read(roomLiveProvider(roomId));
    if (live == null) return;
    final next = merge(live);
    if (identical(next, live)) return;
    _ref.read(roomLiveProvider(roomId).notifier).set(next);
    final out = _celebrationsOf(roomId);
    final held = _heldUnlocks[roomId];
    for (final id in next.decor.keys) {
      if (live.decor.containsKey(id)) continue;
      if (held != null) {
        held.add(id);
      } else {
        out.add(DecorUnlocked(id));
      }
    }
  }

  // --- connection ---------------------------------------------------------

  void _onState(WsConnState state) {
    final wasReady = _wasReady;
    _wasReady = state == WsConnState.ready;
    if (wasReady && !_wasReady) _chatSignals.add(const RoomsStale(null));
    if (state == WsConnState.ready) {
      _setReconnecting(false);
      _onReady();
      return;
    }
    if (_client?.halted ?? false) {
      _setReconnecting(false);
      return;
    }
    _startReconnectTimer();
  }

  /// A new connection has no subscriptions: subscribe every room afresh.
  void _onReady() {
    _subRefs.clear();
    _lastSubAt.clear();
    _unsubscribed.clear();
    for (final t in _resubTimers.values) {
      t.cancel();
    }
    _resubTimers.clear();
    _rooms.forEach(_sendSub);
  }

  void _startReconnectTimer() {
    if (_paused || _reconnectTimer != null) return;
    if (_client?.state == WsConnState.ready) return;
    _reconnectTimer = Timer(_reconnectingAfter, () {
      _reconnectTimer = null;
      if (_paused || _client?.state == WsConnState.ready) return;
      if (_client?.halted ?? false) return;
      _setReconnecting(true);
    });
  }

  void _setReconnecting(bool value) {
    if (!value) {
      _reconnectTimer?.cancel();
      _reconnectTimer = null;
    }
    _ref.read(wsReconnectingProvider.notifier).set(value);
  }

  void _onAppPaused() {
    _paused = true;
    _setReconnecting(false);
    _client?.pause();
  }

  void _onAppResumed() {
    _paused = false;
    _client?.resume();
    if (_client != null) _startReconnectTimer();
    unawaited(_quietly(_ref.read(roomsProvider.notifier).refresh));
  }

  // --- subscriptions ------------------------------------------------------

  void _onRooms(AsyncValue<List<Room>> next) {
    // Only settled lists: a reload may still carry the previous user's.
    if (next is! AsyncData<List<Room>>) return;
    final listed = next.value.take(_maxRooms).toList();
    final rooms = [for (final r in listed) r.id];
    final added = rooms.where((id) => !_rooms.contains(id)).toList();
    final removed = _rooms.where((id) => !rooms.contains(id)).toList();
    final joinedBefore = _joined;
    _rooms = rooms;
    _joined = {
      for (final r in listed)
        if (!r.isOwner) r.id,
    };
    final expected = _ref.read(expectedDeparturesProvider);
    for (final id in removed) {
      _dropRoom(id);
      // A room.kicked already took the room out of [_rooms] (and told the
      // user); one that just disappeared went while the app was paused.
      if (!expected.remove(id) && joinedBefore.contains(id)) {
        _kicks.add(KickNotice(id, KickReason.kicked));
      }
    }
    for (final id in added) {
      _unsubscribed.remove(id);
      _sendSub(id);
    }
  }

  void _sendSub(String roomId) {
    final id = _client?.send('room.sub', {'room_id': roomId});
    if (id == null) return;
    _subRefs[id] = roomId;
    _lastSubAt[roomId] = _now();
  }

  /// Subscribes again, at most once per [_resubscribeGap] for a room;
  /// requests inside the gap become one sub at its end.
  void _resubscribe(String roomId) {
    if (!_rooms.contains(roomId) || _resubTimers.containsKey(roomId)) return;
    final last = _lastSubAt[roomId];
    final wait = last == null
        ? Duration.zero
        : _resubscribeGap - _now().difference(last);
    if (wait <= Duration.zero) {
      _sendSub(roomId);
      return;
    }
    _resubTimers[roomId] = Timer(wait, () {
      _resubTimers.remove(roomId);
      if (_rooms.contains(roomId)) _sendSub(roomId);
    });
  }

  /// Stops following [roomId]: unsubscribes and forgets its live state.
  void _dropRoom(String roomId) {
    _resubTimers.remove(roomId)?.cancel();
    _gapTimers.remove(roomId)?.cancel();
    _client?.send('room.unsub', {'room_id': roomId});
    _unsubscribed.add(roomId);
    final live = roomLiveProvider(roomId);
    if (_ref.read(live.exists)) _ref.read(live.notifier).set(null);
  }

  /// The user left [roomId] (`room.kicked`, or `ROOM_NOT_FOUND` on sub).
  void _leaveRoom(String roomId, KickReason? notice) {
    _joined.remove(roomId);
    final expected = _ref.read(expectedDeparturesProvider).remove(roomId);
    if (_rooms.remove(roomId)) _dropRoom(roomId);
    if (_ref.read(selectedRoomProvider)?.id == roomId) {
      final rooms = _ref.read(roomsProvider).value ?? const <Room>[];
      final own = rooms.where((r) => r.isOwner && r.id != roomId).firstOrNull;
      if (own != null) {
        _ref.read(selectedRoomIdProvider.notifier).select(own.id);
      }
    }
    _refreshRoomsSoon();
    if (notice != null && !expected) _kicks.add(KickNotice(roomId, notice));
  }

  // --- frames -------------------------------------------------------------

  void _onFrame(WsFrame frame) {
    final d = frame.d;
    switch (frame.t) {
      case 'room.kicked':
        final roomId = d['room_id'];
        if (roomId is! String) return;
        // Not listed: nothing to leave, the list just needs catching up.
        if (!_rooms.contains(roomId)) {
          _refreshRoomsSoon();
          return;
        }
        _leaveRoom(roomId, _kickReason(d['reason']));
        return;
      case 'code.invalidated':
        unawaited(_quietly(_ref.read(codesProvider.notifier).refresh));
        return;
      case 'error':
        _onError(d);
        return;
      case 'resync':
        final roomId = d['room_id'];
        if (roomId is String) {
          _chatSignals.add(RoomsStale(roomId));
          _resubscribe(roomId);
        } else {
          _chatSignals.add(const RoomsStale(null));
          [..._rooms].forEach(_resubscribe);
        }
        return;
    }

    final roomId = _roomIdOf(frame);
    if (roomId == null) return;
    if (!_rooms.contains(roomId)) {
      // A late frame for a room the user is no longer in (Review Focus 4).
      if (_unsubscribed.add(roomId)) {
        _client?.send('room.unsub', {'room_id': roomId});
      }
      return;
    }
    if (const {
      'member.joined',
      'member.leaving',
      'checkin.updated',
      'message.new',
    }.contains(frame.t)) {
      _live.add((roomId: roomId, frame: frame));
    }
    if (const {
      'member.joined',
      'member.left',
      'member.leaving',
      'presence.update',
      'message.new',
      'message.removed',
    }.contains(frame.t)) {
      _widgetTouches.add(roomId);
    }
    switch (frame.t) {
      case 'room.snapshot' ||
          'member.joined' ||
          'member.left' ||
          'member.leaving' ||
          'presence.update':
        _reduce(roomId, (live) => reduceRoom(live, frame));
        // A snapshot that outlived its connection promises nothing.
        if (frame.t == 'room.snapshot' && _client?.state == WsConnState.ready) {
          _chatSignals.add(RoomSynced(roomId));
        }
      case 'pet.action':
        final target = d['target_user_id'];
        if (target is! String) return;
        final from = d['from_user_id'];
        _petActionsOf(roomId).add(
          PetAction(
            targetUserId: target,
            fromUserId: from is String ? from : null,
          ),
        );
      case 'checkin.updated':
        final user = d['user_id'];
        if (user is String && user != _me) {
          final bonus = d['bonus_gained'];
          _celebrationsOf(roomId)
              .add(OtherCheckedIn(user, bonus is num ? bonus.toInt() : 0));
        }
        _mergeAndCelebrate(roomId, (live) => reduceRoom(live, frame).state!);
      case 'decor.unlocked':
        _mergeAndCelebrate(roomId, (live) => reduceRoom(live, frame).state!);
      case 'message.new' ||
          'message.translated' ||
          'message.polished' ||
          'message.removed':
        _chatSignals.add(ChatFrame(frame));
    }
  }

  void _onError(Map<String, Object?> d) {
    final ref = d['ref'];
    final roomId = ref is String ? _subRefs.remove(ref) : null;
    if (roomId == null || !_rooms.contains(roomId)) return;
    switch (d['code']) {
      case 'ROOM_NOT_FOUND':
        _leaveRoom(roomId, null);
      case 'INTERNAL':
        // The server has cancelled the subscription, also an earlier one.
        _chatSignals.add(RoomsStale(roomId));
        _retrySub(roomId);
      case 'RATE_LIMITED':
        _retrySub(roomId);
    }
  }

  void _retrySub(String roomId) {
    _resubTimers[roomId]?.cancel();
    _resubTimers[roomId] = Timer(_retrySubAfter, () {
      _resubTimers.remove(roomId);
      if (_rooms.contains(roomId)) _sendSub(roomId);
    });
  }

  void _reduce(String roomId, ReduceResult Function(RoomLive? live) reducer) {
    final notifier = _ref.read(roomLiveProvider(roomId).notifier);
    final result = reducer(_ref.read(roomLiveProvider(roomId)));
    notifier.set(result.state);
    if (result.state?.buffered.isEmpty ?? true) {
      _gapTimers.remove(roomId)?.cancel();
    }
    for (final effect in result.effects) {
      switch (effect) {
        case Resubscribe():
          _resubscribe(effect.roomId);
        case StartGapTimer():
          _gapTimers[effect.roomId] ??= Timer(_gapWait, () {
            _gapTimers.remove(effect.roomId);
            _onGapTimeout(effect.roomId);
          });
        case MembershipChanged():
          _refreshRoomsSoon();
      }
    }
  }

  void _onGapTimeout(String roomId) {
    final live = _ref.read(roomLiveProvider(roomId));
    if (live == null || live.buffered.isEmpty || !_rooms.contains(roomId)) {
      return;
    }
    _reduce(roomId, (_) => gapTimedOut(live));
  }

  /// One `roomsProvider.refresh()` for every member change within 500 ms.
  void _refreshRoomsSoon() {
    _roomsRefreshTimer ??= Timer(_roomsRefreshMerge, () {
      _roomsRefreshTimer = null;
      unawaited(_quietly(_ref.read(roomsProvider.notifier).refresh));
    });
  }

  static String? _roomIdOf(WsFrame frame) {
    final id = frame.d['room_id'];
    if (id is String) return id;
    final room = frame.d['room'];
    if (frame.t == 'room.snapshot' && room is Map<String, Object?>) {
      final roomId = room['id'];
      if (roomId is String) return roomId;
    }
    return null;
  }

  static KickReason _kickReason(Object? raw) => switch (raw) {
    'left' => KickReason.left,
    'dissolved' => KickReason.dissolved,
    _ => KickReason.kicked,
  };

  /// A failed reload keeps what is shown; the next trigger tries again.
  static Future<void> _quietly(Future<void> Function() reload) async {
    try {
      await reload();
    } on AppFailure {
      // Keep what is shown.
    }
  }

  void _dispose() {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    for (final t in [..._resubTimers.values, ..._gapTimers.values]) {
      t.cancel();
    }
    _roomsRefreshTimer?.cancel();
    _reconnectTimer?.cancel();
    unawaited(_kicks.close());
    unawaited(_chatSignals.close());
    unawaited(_live.close());
    unawaited(_widgetTouches.close());
    for (final c in _petActions.values) {
      unawaited(c.close());
    }
    for (final c in _celebrations.values) {
      unawaited(c.close());
    }
  }
}

/// The session's [RealtimeCoordinator]. `PetBridgeApp` keeps it alive.
final realtimeCoordinatorProvider = Provider<RealtimeCoordinator>((ref) {
  // A new user gets a fresh coordinator even when the client stays null.
  ref.watch(readyUserIdProvider);
  final coordinator = RealtimeCoordinator(ref, ref.watch(wsClientProvider));
  // `inactive` (e.g. the notification shade) is deliberately not handled.
  final lifecycle = AppLifecycleListener(
    onPause: coordinator._onAppPaused,
    onResume: coordinator._onAppResumed,
  );
  ref.onDispose(() {
    lifecycle.dispose();
    coordinator._dispose();
  });
  return coordinator;
});
