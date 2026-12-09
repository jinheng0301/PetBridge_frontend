import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:petbridge/app/app.dart';
import 'package:petbridge/config/env.dart';
import 'package:petbridge/core/analytics/analytics.dart';
import 'package:petbridge/core/analytics/firebase_analytics_sink.dart';
import 'package:petbridge/core/app_version.dart';
import 'package:petbridge/core/monitoring/crash_reporter.dart';
import 'package:petbridge/core/storage/prefs_store.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/chat/data/chat_database.dart';
import 'package:petbridge/features/widget/background/widget_background.dart';
import 'package:petbridge/shared/widgets/error_fallback.dart';

/// Connects the features to each other. Pass to the root [ProviderScope].
final List<Override> appOverrides = [
  ...authNetworkOverrides,
  onLogoutProvider.overrideWith(
    (ref) => ref.watch(chatDatabasesProvider).delete,
  ),
];

/// Wires global setup, then starts the app inside a [ProviderScope].
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Before anything else can fail, so startup crashes are caught too.
  final crashReporter = await _installCrashReporting();
  if (kReleaseMode) ErrorWidget.builder = (_) => const ErrorFallback();
  // Silent `widget.refresh` pushes while the app is closed (F5b).
  FirebaseMessaging.onBackgroundMessage(widgetBackgroundHandler);
  final version = await readAppVersion(
    () async => (await PackageInfo.fromPlatform()).version,
  );
  // The switch is read before the first frame (F6 spec 6.4).
  final analytics = await createAnalytics(
    PrefsStore(),
    crashReporter is FirebaseCrashReporter
        ? FirebaseAnalyticsSink()
        : const NoAnalyticsSink(),
    env: Env.env,
  );
  runApp(
    ProviderScope(
      overrides: [
        ...appOverrides,
        appVersionProvider.overrideWithValue(version),
        crashReporterProvider.overrideWithValue(crashReporter),
        analyticsProvider.overrideWithValue(analytics),
      ],
      child: const PetBridgeApp(),
    ),
  );
}

/// Firebase and Crashlytics (F6 spec 6.3). Debug builds collect nothing. If
/// Firebase cannot start, the app runs without crash reporting.
Future<CrashReporter> _installCrashReporting() async {
  try {
    await Firebase.initializeApp();
    final crashlytics = FirebaseCrashlytics.instance;
    await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
    await crashlytics.setCustomKey('env', Env.env);
    FlutterError.onError = crashlytics.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(crashlytics.recordError(error, stack, fatal: true));
      return true;
    };
    return FirebaseCrashReporter(crashlytics);
  } on Object catch (e) {
    debugPrint('crash reporting: init failed ($e)');
    return const NoopCrashReporter();
  }
}

/// The installed version; if it cannot be read the app still starts, as
/// `1.0.0` (never above a real floor, so at worst it is asked to update).
@visibleForTesting
Future<String> readAppVersion(Future<String> Function() read) async {
  try {
    return await read();
  } on Object catch (e) {
    debugPrint('app version: read failed ($e)');
    return '1.0.0';
  }
}
