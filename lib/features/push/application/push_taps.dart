import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/app/router/app_router.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/push/application/push_startup.dart';
import 'package:petbridge/features/push/data/push_platform.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';
import 'package:petbridge/features/widget/data/widget_launches.dart';

/// Where a tapped notification leads (frontend TRD 15.1), or `null` for
/// payloads the app does not open anything for (`widget.refresh`, unknown
/// types, a message without a room).
String? routeForTap(PushTap tap) {
  final room = tap.roomId;
  final peer = tap.peerId;
  return switch (tap.type) {
    'message' when room == null => null,
    'message' when peer != null => Routes.dmPath(room!, peer),
    'message' => Routes.noticePath(room!),
    // Someone replied to the user's notice: the notice board.
    'notice_reply' when room != null => Routes.noticePath(room),
    'member_joined' ||
    'checkin_nudge' ||
    'member_leaving' ||
    'member_returned' ||
    'kicked' ||
    'dissolved' ||
    'code_void' => Routes.home,
    // A widget tap: the room it showed (selected if still listed), or home.
    'widget_open' => Routes.home,
    _ => null,
  };
}

/// The tap a home screen widget URI stands for (F5b spec 6.6), or `null`
/// when [uri] is not one of the widget's.
PushTap? tapFromWidgetUri(Uri uri) {
  if (uri.scheme != 'petbridge' || uri.host != 'widget') return null;
  final room = uri.queryParameters['room'];
  return PushTap(
    type: 'widget_open',
    roomId: room != null && room.isNotEmpty ? room : null,
  );
}

/// Opens a location from a notification or banner; a recorder in tests.
/// Room pages (a dm, the notice board) open over the chat tab, so back
/// returns to the conversation list; tabs are simply gone to.
final pushNavigateProvider = Provider<void Function(String location)>((ref) {
  final router = ref.watch(routerProvider);
  return (location) {
    if (!location.startsWith('/room/')) {
      router.go(location);
      return;
    }
    router.go(Routes.homeChat);
    unawaited(router.push<void>(location));
  };
});

/// Opens the page a tapped notification (or home screen widget) is about.
/// A tap waits until the session is ready and the room list has loaded
/// (a cold start); if the session ends up anywhere else (signed out,
/// come-back page, onboarding) the tap is dropped. A room no longer
/// listed (removed, dissolved) only leads home.
final pushTapRouterProvider = Provider<void>((ref) {
  final platform = ref.watch(pushPlatformProvider);
  PushTap? pending;

  void tryOpen() {
    final tap = pending;
    if (tap == null) return;
    final session = ref.read(sessionControllerProvider);
    if (session is SessionUnknown) return;
    if (session is! SessionReady) {
      pending = null;
      return;
    }
    final rooms = ref.read(roomsProvider);
    if (rooms.isLoading) return;
    pending = null;
    final route = routeForTap(tap);
    if (route == null) return;
    final listed = rooms.value ?? const [];
    final room = tap.roomId;
    if (room == null || !listed.any((r) => r.id == room)) {
      ref.read(pushNavigateProvider)(Routes.home);
      return;
    }
    ref.read(selectedRoomIdProvider.notifier).select(room);
    ref.read(pushNavigateProvider)(route);
  }

  void receive(PushTap tap) {
    if (routeForTap(tap) == null) return;
    pending = tap;
    tryOpen();
  }

  ref
    // A microtask later, the room list has started loading for the new
    // session instead of still showing the previous one.
    ..listen(
      sessionControllerProvider,
      (_, _) => unawaited(Future.microtask(tryOpen)),
    )
    ..listen(roomsProvider, (_, _) => tryOpen());

  StreamSubscription<PushTap>? taps;
  StreamSubscription<Uri>? widgetTaps;
  var disposed = false;
  ref.onDispose(() {
    disposed = true;
    unawaited(taps?.cancel());
    unawaited(widgetTaps?.cancel());
  });
  final launches = ref.watch(widgetLaunchesProvider);
  void receiveWidget(Uri uri) {
    final tap = tapFromWidgetUri(uri);
    if (tap != null) receive(tap);
  }

  unawaited(
    ref.read(pushStartupProvider.future).then((_) async {
      if (disposed) return;
      taps = platform.taps.listen(receive);
      widgetTaps = launches.clicks.listen(receiveWidget);
      final initial = await platform.initialTap();
      if (disposed || pending != null) return;
      if (initial != null) {
        receive(initial);
        return;
      }
      final fromWidget = await launches.initial();
      if (!disposed && fromWidget != null && pending == null) {
        receiveWidget(fromWidget);
      }
    }),
  );
});
