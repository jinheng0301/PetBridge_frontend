import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:petbridge/config/env.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/dio_client.dart';
import 'package:petbridge/core/network/interceptors/error_map_interceptor.dart';
import 'package:petbridge/core/network/token_refresher.dart';
import 'package:petbridge/core/storage/prefs_store.dart';
import 'package:petbridge/core/storage/secure_store.dart';
import 'package:petbridge/features/onboarding/application/locale_resolver.dart';
import 'package:petbridge/features/widget/application/widget_sync.dart';
import 'package:petbridge/features/widget/data/widget_cache.dart';
import 'package:petbridge/features/widget/data/widget_sink.dart';
import 'package:petbridge/features/widget/data/widget_snapshot_source.dart';

/// An access token with less than this left is not used: the background
/// never refreshes (that would race the app for the refresh token).
const _minTokenLife = Duration(seconds: 60);

/// FCM's handler for data messages while the app is not in front. Runs in
/// its own isolate: no Riverpod, no app state. Only `widget.refresh` is
/// handled (spec 6.3); every other push is shown by the system.
@pragma('vm:entry-point')
Future<void> widgetBackgroundHandler(RemoteMessage message) async {
  if (message.data['type'] != 'widget.refresh') return;
  try {
    await Firebase.initializeApp();
    final prefs = PrefsStore();
    final locale = await backgroundLocale(
      prefs,
      PlatformDispatcher.instance.locale,
    );
    await handleWidgetRefresh(
      data: message.data,
      store: FlutterSecureStore(),
      now: DateTime.now(),
      syncFor: (dio, stillSignedIn) => WidgetSync(
        source: WidgetSnapshotSource(dio),
        cache: PrefsWidgetCache(),
        sink: const HomeWidgetSink(),
        privacy: prefs.widgetPrivacy,
        l10n: () => lookupAppLocalizations(locale),
        localeTag: () => localeTag(locale),
        now: DateTime.now,
        stillSignedIn: stillSignedIn,
      ),
    );
  } on Object catch (e) {
    debugPrint('widget: background refresh failed ($e)');
  }
}

/// Refreshes the widget for a `widget.refresh` push with the stored access
/// token as it is: missing, unreadable or expiring → nothing happens; a
/// rejected token is neither refreshed nor cleared. Nothing is written if
/// the user signed out (the token changed) while the request ran.
Future<void> handleWidgetRefresh({
  required Map<String, dynamic> data,
  required SecureStore store,
  required WidgetSync Function(Dio dio, Future<bool> Function() stillSignedIn)
  syncFor,
  required DateTime now,
}) async {
  if (data['type'] != 'widget.refresh') return;
  final access = (await store.read())?.access;
  if (access == null) return;
  final exp = jwtExpiry(access);
  if (exp == null || exp.difference(now) < _minTokenLife) return;
  final dio = Dio(
    BaseOptions(
      baseUrl: apiOrigin(Env.apiBaseUrl),
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Authorization': 'Bearer $access'},
    ),
  )..interceptors.add(ErrorMapInterceptor());
  try {
    await syncFor(
      dio,
      () async => (await store.read())?.access == access,
    ).sync();
  } finally {
    dio.close();
  }
}

/// The UI language picked in the app, else the system's, else English.
Future<Locale> backgroundLocale(PrefsStore prefs, Locale system) async {
  final tag = await prefs.uiLocale();
  return tag == null ? resolveAppLocale(system) : localeFromTag(tag);
}
