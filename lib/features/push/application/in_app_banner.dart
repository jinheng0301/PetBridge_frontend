import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleListener, WidgetsBinding;
import 'package:flutter/widgets.dart' as widgets show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/app/router/app_router.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/core/realtime/ws_frame.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/data/chat_repository.dart';
import 'package:petbridge/features/push/application/push_taps.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';

/// What a banner is about; each has the backend's push text (TRD 7.7).
enum BannerKind { message, joined, checkin, leaving, returned }

/// A live event worth a banner: who did it, and where tapping leads.
class BannerEvent {
  const new({
    required this.kind,
    required this.roomId,
    required this.actorId,
    required this.route,
  });

  final BannerKind kind;
  final String roomId;
  final String actorId;
  final String route;
}

/// Whether [frame] in [roomId] gets a banner for [me] (design 6.4), and
/// which. Never for the user's own actions, nor for what the user is
/// looking at: the dm or notice board it is in ([currentPath]), or the
/// room tab with this room selected. A check-in only while the user has
/// not checked in there today ([checkedInToday]) and no check-in banner
/// for this room showed today ([nudgedToday]). [message] is the decoded
/// `message.new`; without it a message gets no banner.
BannerEvent? bannerFor({
  required String me,
  required String roomId,
  required WsFrame frame,
  required ChatMessage? message,
  required String? currentPath,
  required String? selectedRoomId,
  required bool checkedInToday,
  required bool nudgedToday,
}) {
  final onThisRoom = currentPath == Routes.home && selectedRoomId == roomId;
  BannerEvent? about(BannerKind kind, Object? actor) {
    if (actor is! String || actor == me || onThisRoom) return null;
    return BannerEvent(
      kind: kind,
      roomId: roomId,
      actorId: actor,
      route: Routes.home,
    );
  }

  final d = frame.d;
  switch (frame.t) {
    case 'message.new':
      if (message == null || message.mine || message.senderId == me) {
        return null;
      }
      final route = switch (message.conversation) {
        DmConversation(:final peerId) => Routes.dmPath(roomId, peerId),
        NoticeConversation() => Routes.noticePath(roomId),
        // Replies reach the poster through the inbox and push, and are
        // not news to anyone else.
        ReplyConversation() => null,
      };
      if (route == null) return null;
      if (currentPath == route) return null;
      return BannerEvent(
        kind: BannerKind.message,
        roomId: roomId,
        actorId: message.senderId,
        route: route,
      );
    case 'member.joined':
      final member = d['member'];
      return about(
        BannerKind.joined,
        member is Map<String, Object?> ? member['user_id'] : null,
      );
    case 'member.leaving':
      final leaving = d['leaving_at'] is String;
      return about(
        leaving ? BannerKind.leaving : BannerKind.returned,
        d['user_id'],
      );
    case 'checkin.updated':
      if (checkedInToday || nudgedToday) return null;
      return about(BannerKind.checkin, d['user_id']);
  }
  return null;
}

/// The banner on screen.
class ShownBanner {
  const new({
    required this.kind,
    required this.roomId,
    required this.route,
    this.nickname,
    this.petType,
  });

  final BannerKind kind;
  final String roomId;
  final String route;

  /// `null` when unknown; the banner then says "a friend".
  final String? nickname;
  final String? petType;
}

/// The coordinator's live room events; tests feed their own.
final liveRoomEventsProvider = Provider<Stream<LiveRoomEvent>>(
  (ref) => ref.watch(realtimeCoordinatorProvider).liveEvents,
);

/// The path of the page on screen, read when an event arrives. The top
/// route's state covers pages opened with `push` (a dm over the chat tab);
/// the match list's own uri still names the tab under them.
final currentLocationProvider = Provider<String? Function()>((ref) {
  final router = ref.watch(routerProvider);
  return () {
    try {
      return router.state.uri.path;
    } on Object {
      return null;
    }
  };
});

/// Shows one banner at a time for live room events while the app is in
/// front: a newer one replaces the older, and each clears after
/// [showFor]. The text never includes what a letter says.
class InAppBanner extends Notifier<ShownBanner?> {
  static const showFor = Duration(seconds: 3);

  Timer? _timer;

  /// `room|yyyy-mm-dd` (local date) of check-in banners shown.
  final _nudged = <String>{};
  bool _resumed = true;

  @override
  ShownBanner? build() {
    ref.watch(readyUserIdProvider);
    final now = WidgetsBinding.instance.lifecycleState;
    _resumed = now == null || now == widgets.AppLifecycleState.resumed;
    final lifecycle = AppLifecycleListener(
      onStateChange: (s) => _resumed = s == widgets.AppLifecycleState.resumed,
    );
    final sub = ref.watch(liveRoomEventsProvider).listen(_onEvent);
    ref.onDispose(() {
      _timer?.cancel();
      lifecycle.dispose();
      unawaited(sub.cancel());
    });
    return null;
  }

  void _onEvent(LiveRoomEvent e) {
    final me = ref.read(readyUserIdProvider);
    if (!_resumed || me == null) return;
    final frame = e.frame;
    final message = frame.t == 'message.new' ? _decode(frame) : null;
    final live = ref.read(roomLiveProvider(e.roomId));
    final mine = live?.members.where((m) => m.userId == me).firstOrNull;
    final serverNow = ref.read(serverClockProvider)();
    final local = ref.read(clockProvider)().toLocal();
    final dayKey = '${e.roomId}|${local.year}-${local.month}-${local.day}';
    final event = bannerFor(
      me: me,
      roomId: e.roomId,
      frame: frame,
      message: message,
      currentPath: ref.read(currentLocationProvider)(),
      selectedRoomId: ref.read(selectedRoomProvider)?.id,
      checkedInToday: mine?.checkinExpiresAt?.isAfter(serverNow) ?? false,
      nudgedToday: _nudged.contains(dayKey),
    );
    if (event == null) return;
    if (event.kind == BannerKind.checkin) _nudged.add(dayKey);

    String? nickname;
    String? petType;
    if (message != null) {
      nickname = message.senderNickname;
      petType = message.senderPet;
    } else {
      final joined = frame.d['member'];
      final actor = live?.members
          .where((m) => m.userId == event.actorId)
          .firstOrNull;
      nickname = actor?.nickname;
      petType = actor?.petType;
      if (joined is Map<String, Object?>) {
        final n = joined['nickname'];
        final p = joined['pet_type'];
        if (n is String) nickname = n;
        if (p is String) petType = p;
      }
    }

    _timer?.cancel();
    _timer = Timer(showFor, () => state = null);
    state = ShownBanner(
      kind: event.kind,
      roomId: event.roomId,
      route: event.route,
      nickname: nickname == null || nickname.isEmpty ? null : nickname,
      petType: petType,
    );
  }

  ChatMessage? _decode(WsFrame frame) {
    final json = frame.d['message'];
    if (json is! Map<String, Object?>) return null;
    return ref.read(chatRepositoryProvider)?.decode(json);
  }

  void dismiss() {
    _timer?.cancel();
    state = null;
  }

  /// The banner was tapped: show its room and page.
  void open(ShownBanner banner) {
    dismiss();
    ref.read(selectedRoomIdProvider.notifier).select(banner.roomId);
    ref.read(pushNavigateProvider)(banner.route);
  }
}

final inAppBannerProvider = NotifierProvider<InAppBanner, ShownBanner?>(
  InAppBanner.new,
);
