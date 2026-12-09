import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/core/analytics/analytics.dart';
import 'package:petbridge/core/storage/prefs_store.dart';
import 'package:petbridge/features/push/application/device_registrar.dart';
import 'package:petbridge/features/push/data/push_platform.dart';

/// What the push switch in settings shows (design 6.6).
enum PushSwitch {
  /// Switched on and the system allows notifications.
  on,

  /// Switched off by the user.
  off,

  /// Switched on, but the system does not allow notifications: the switch
  /// shows off, with a way to the system settings.
  blockedBySystem,
}

/// The push switch: the user's choice combined with the system permission.
/// Rechecked whenever the app comes back to the front, since the user may
/// have changed the permission in system settings. Every change pokes the
/// device registration, which sends `""` as the token without permission.
class PushStatus extends AsyncNotifier<PushSwitch> {
  @override
  Future<PushSwitch> build() {
    final lifecycle = AppLifecycleListener(
      onResume: () => unawaited(recheck()),
    );
    ref.onDispose(lifecycle.dispose);
    return _compute();
  }

  Future<PushSwitch> _compute() async {
    final enabled = await ref.read(prefsStoreProvider).pushEnabled();
    if (!enabled) return PushSwitch.off;
    final permission = await ref.read(pushPlatformProvider).permission();
    return permission == PushPermission.granted
        ? PushSwitch.on
        : PushSwitch.blockedBySystem;
  }

  /// Reads the permission again and re-registers if anything changed.
  Future<void> recheck() async {
    final next = await _compute();
    if (!ref.mounted) return;
    state = AsyncData(next);
    ref.read(deviceRegistrarProvider)?.poke();
  }

  /// The user flipped the switch. Turning it on without permission asks
  /// the system where it still may, else opens the system settings.
  Future<void> setEnabled(bool on) async {
    await ref.read(prefsStoreProvider).setPushEnabled(on);
    if (on) {
      final platform = ref.read(pushPlatformProvider);
      final analytics = ref.read(analyticsProvider);
      switch (await platform.permission()) {
        case PushPermission.granted:
          break;
        case PushPermission.denied:
          final result = await platform.requestPermission();
          analytics.log(
            AnalyticsEvent.pushPermissionResult(
              granted: result == PushPermission.granted,
            ),
          );
        case PushPermission.permanentlyDenied:
          await platform.openSystemSettings();
      }
    }
    if (ref.mounted) await recheck();
  }
}

final pushStatusProvider = AsyncNotifierProvider<PushStatus, PushSwitch>(
  PushStatus.new,
);
