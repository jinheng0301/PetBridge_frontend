import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/core/analytics/analytics_event.dart';
import 'package:petbridge/core/storage/prefs_store.dart';

export 'package:petbridge/core/analytics/analytics_event.dart';

/// The analytics SDK behind [Analytics] (Firebase in the app).
abstract interface class AnalyticsSink {
  Future<void> log(String name, Map<String, Object> params);

  Future<void> setEnabled(bool on);

  Future<void> setUserProperty(String name, String? value);
}

/// Sends nothing: tests, and when Firebase could not start.
class NoAnalyticsSink implements AnalyticsSink {
  const new();

  @override
  Future<void> log(String name, Map<String, Object> params) async {}

  @override
  Future<void> setEnabled(bool on) async {}

  @override
  Future<void> setUserProperty(String name, String? value) async {}
}

/// The only analytics API feature code uses (TRD 19.1). Drops everything
/// while the "share usage data" switch is off, and never lets an SDK error
/// reach the caller.
class Analytics {
  new(this._sink, {required this._enabled});

  final AnalyticsSink _sink;
  bool _enabled;

  bool get enabled => _enabled;

  void log(AnalyticsEvent event) {
    if (!_enabled) return;
    _quietly(() => _sink.log(event.name, event.params));
  }

  Future<void> setEnabled(bool on) async {
    _enabled = on;
    try {
      await _sink.setEnabled(on);
    } on Object {
      // Analytics never breaks the app.
    }
  }

  void setUserProperty(String name, String? value) =>
      _quietly(() => _sink.setUserProperty(name, value));

  void _quietly(Future<void> Function() call) {
    try {
      unawaited(call().catchError((Object _) {}));
    } on Object {
      // A sink that throws synchronously.
    }
  }
}

/// Reads the switch before the first frame, so nothing is sent for a user
/// who turned it off (F6 plan, Review Focus 3).
Future<Analytics> createAnalytics(
  PrefsStore prefs,
  AnalyticsSink sink, {
  required String env,
}) async {
  var on = true;
  try {
    on = await prefs.analyticsEnabled();
  } on Object {
    // Keep the default.
  }
  final analytics = Analytics(sink, enabled: on);
  await analytics.setEnabled(on);
  analytics.setUserProperty('env', env);
  return analytics;
}

/// Bootstrap overrides it with the Firebase-backed instance.
final analyticsProvider = Provider<Analytics>(
  (_) => Analytics(const NoAnalyticsSink(), enabled: true),
);
