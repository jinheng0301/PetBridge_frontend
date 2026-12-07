import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/dio_client.dart';
import 'package:petbridge/core/storage/prefs_store.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/onboarding/application/locale_resolver.dart';
import 'package:petbridge/features/onboarding/application/ui_locale.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';
import 'package:petbridge/features/safety/application/blocks.dart';
import 'package:petbridge/features/widget/application/widget_sync.dart';
import 'package:petbridge/features/widget/data/widget_cache.dart';
import 'package:petbridge/features/widget/data/widget_sink.dart';
import 'package:petbridge/features/widget/data/widget_snapshot_source.dart';

/// Merges pokes into snapshot requests: one [debounce] after the last
/// poke, and never sooner than [minGap] after the previous request
/// (the snapshot allows 30 a minute; spec 6.3).
class WidgetDriver {
  new({
    required this._sync,
    this.debounce = const Duration(seconds: 2),
    this.minGap = const Duration(seconds: 10),
  });

  final WidgetSync _sync;
  final Duration debounce;
  final Duration minGap;

  Timer? _debounce;
  Timer? _cooldown;
  bool _waiting = false;
  bool _disposed = false;

  void poke() {
    if (_disposed) return;
    _debounce?.cancel();
    _debounce = Timer(debounce, _due);
  }

  void _due() {
    if (_cooldown?.isActive ?? false) {
      _waiting = true;
      return;
    }
    _waiting = false;
    _cooldown = Timer(minGap, () {
      if (_waiting && !_disposed) _due();
    });
    unawaited(_sync.sync());
  }

  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    _cooldown?.cancel();
  }
}

/// The app's [WidgetSync], over the signed-in Dio (which may refresh the
/// token: the app is in front).
final widgetSyncProvider = Provider<WidgetSync>((ref) {
  final prefs = ref.watch(prefsStoreProvider);
  return WidgetSync(
    source: WidgetSnapshotSource(ref.watch(dioProvider)),
    cache: PrefsWidgetCache(),
    sink: const HomeWidgetSink(),
    privacy: prefs.widgetPrivacy,
    l10n: () => lookupAppLocalizations(ref.read(uiLocaleProvider)),
    localeTag: () => localeTag(ref.read(uiLocaleProvider)),
    now: ref.read(clockProvider),
  );
});

/// Room ids of live frames that change the widget.
final widgetTouchesProvider = Provider<Stream<String>>(
  (ref) => ref.watch(realtimeCoordinatorProvider).widgetTouches,
);

/// Keeps the widget fresh while the app runs (spec 6.3). `PetBridgeApp`
/// keeps it alive. Signed out or in the deletion grace period → the
/// signed-out widget; onboarding or still restoring → left alone.
final widgetDriverProvider = Provider<void>((ref) {
  // `null`: leave the widget alone; "": signed out; else the user's id.
  final userId = ref.watch(
    sessionControllerProvider.select<String?>(
      (s) => switch (s) {
        SessionReady(:final me) => me.id,
        SessionUnauthenticated() || SessionPendingDeletion() => '',
        _ => null,
      },
    ),
  );
  final sync = ref.watch(widgetSyncProvider);
  if (userId == null) return;
  if (userId.isEmpty) {
    unawaited(sync.signOut());
    return;
  }

  final driver = WidgetDriver(sync: sync);
  final lifecycle = AppLifecycleListener(onResume: driver.poke);
  final touches = ref.watch(widgetTouchesProvider).listen((_) => driver.poke());
  ref
    ..listen(roomsProvider, (_, next) {
      final rooms = next.value;
      if (rooms == null) return;
      final titles = <String, String>{
        for (final r in rooms)
          if (!r.isOwner && (r.owner?.nickname ?? '').isNotEmpty)
            r.id: r.owner!.nickname!,
      };
      unawaited(sync.saveRoomTitles(titles).whenComplete(driver.poke));
    })
    ..listen(blocksProvider, (prev, next) {
      if (prev?.value != null && next.value != null) driver.poke();
    })
    ..listen(uiLocaleProvider, (_, _) => unawaited(sync.rerender()))
    ..onDispose(() {
      lifecycle.dispose();
      unawaited(touches.cancel());
      driver.dispose();
    });
  driver.poke();
});
