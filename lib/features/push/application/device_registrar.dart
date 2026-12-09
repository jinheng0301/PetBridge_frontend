import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/core/analytics/analytics.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/storage/install_id.dart';
import 'package:petbridge/core/storage/prefs_store.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/onboarding/application/locale_resolver.dart';
import 'package:petbridge/features/onboarding/application/ui_locale.dart';
import 'package:petbridge/features/push/application/push_startup.dart';
import 'package:petbridge/features/push/application/widget_added.dart';
import 'package:petbridge/features/push/data/device_repository.dart';
import 'package:petbridge/features/push/data/push_platform.dart';
import 'package:petbridge/features/widget/data/widget_sink.dart';
import 'package:petbridge/gen/exports.dart';

/// Tells the backend how to reach this installation (frontend TRD 15.1).
///
/// [poke] whenever something that goes into the registration may have
/// changed; pokes within [debounce] collapse into one request, and a body
/// equal to the last one sent is not sent again. Failures are logged only:
/// the next poke tries again.
class DeviceRegistrar {
  new({
    required this._repository,
    required this._platform,
    required this._installId,
    required this._pushEnabled,
    required this._locale,
    required this._widgetInstalled,
    this._onWidgetChecked,
    this.debounce = const Duration(milliseconds: 500),
  });

  final DeviceRepository _repository;
  final PushPlatform _platform;
  final Future<String> Function() _installId;
  final Future<bool> Function() _pushEnabled;
  final String Function() _locale;
  final Future<bool> Function() _widgetInstalled;

  /// Hears each widget check's answer (for `widget_added`).
  final Future<void> Function(bool installed)? _onWidgetChecked;
  final Duration debounce;

  Timer? _timer;
  String? _lastSent;
  bool _disposed = false;

  void poke() {
    if (_disposed) return;
    _timer?.cancel();
    _timer = Timer(debounce, () => unawaited(_send()));
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
  }

  Future<void> _send() async {
    try {
      final body = await _body();
      final key = jsonEncode(body.toJson());
      if (_disposed || key == _lastSent) return;
      await _repository.register(body);
      if (!_disposed) _lastSent = key;
    } on AppFailure catch (f) {
      debugPrint('push: device registration failed (${f.code})');
    } on Object catch (e) {
      debugPrint('push: device registration failed ($e)');
    }
  }

  Future<DeviceRegistration> _body() async {
    final receives =
        await _pushEnabled() &&
        await _platform.permission() == PushPermission.granted;
    // "" rather than null: the generated model drops null fields, and the
    // backend reads "" as "this device takes no pushes".
    final token = receives ? await _platform.token() ?? '' : '';
    return DeviceRegistration(
      installId: await _installId(),
      platform: DeviceRegistrationPlatform.android,
      pushToken: token,
      locale: _locale(),
      widgetInstalled: await _installed(),
    );
  }

  /// Analytics only: never lets a failure change the registration.
  void _report(bool installed) {
    final hook = _onWidgetChecked;
    if (hook == null) return;
    try {
      unawaited(hook(installed).catchError((Object _) {}));
    } on Object {
      // A hook that throws at once.
    }
  }

  Future<bool> _installed() async {
    try {
      final installed = await _widgetInstalled();
      _report(installed);
      return installed;
    } on Object catch (e) {
      debugPrint('push: widget check failed ($e)');
      return false;
    }
  }
}

/// Whether a PetBridge widget is on the home screen (`widget_installed`).
/// Checked on every registration, so adding or removing the widget is
/// reported the next time the app comes to the front (spec 6.4).
final widgetInstalledProvider = Provider<Future<bool> Function()>(
  (ref) => const HomeWidgetSink().anyInstalled,
);

/// The signed-in user's id, onboarded or not: registering a device needs
/// only a login (backend TRD 7.7). `null` otherwise, including during a
/// pending deletion, when the backend sends no pushes.
final signedInUserIdProvider = Provider<String?>(
  (ref) => ref.watch(
    sessionControllerProvider.select(
      (s) => switch (s) {
        SessionReady(:final me) || SessionNeedsOnboarding(:final me) => me.id,
        _ => null,
      },
    ),
  ),
);

/// This user's [DeviceRegistrar]; `null` when nobody is signed in. A new
/// user gets a new one, so nothing carries over between accounts. It
/// registers once Firebase is up, then again on token refreshes and UI
/// language changes; settings poke it for the push switch.
final deviceRegistrarProvider = Provider<DeviceRegistrar?>((ref) {
  if (ref.watch(signedInUserIdProvider) == null) return null;
  final platform = ref.watch(pushPlatformProvider);
  final prefs = ref.watch(prefsStoreProvider);
  final analytics = ref.watch(analyticsProvider);
  final registrar = DeviceRegistrar(
    repository: ref.watch(deviceRepositoryProvider),
    platform: platform,
    installId: () => ref.read(installIdProvider.future),
    pushEnabled: prefs.pushEnabled,
    locale: () => localeTag(ref.read(uiLocaleProvider)),
    widgetInstalled: ref.watch(widgetInstalledProvider),
    onWidgetChecked: (installed) =>
        trackWidgetInstalled(prefs, analytics, installed: installed),
  );
  var started = false;
  void poke() {
    if (started) registrar.poke();
  }

  final sub = platform.tokenRefreshes.listen((_) => poke());
  // Back in front: the user may have changed notifications in system
  // settings, and a failed registration gets another go.
  final lifecycle = AppLifecycleListener(onResume: poke);
  ref
    ..listen(uiLocaleProvider, (_, _) => poke())
    ..onDispose(() {
      lifecycle.dispose();
      unawaited(sub.cancel());
      registrar.dispose();
    });
  unawaited(
    ref.read(pushStartupProvider.future).whenComplete(() {
      started = true;
      registrar.poke();
    }),
  );
  return registrar;
});
