import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:petbridge/core/analytics/analytics.dart';

/// Firebase Analytics. Its parameters take only strings and numbers, so
/// booleans go as 1 / 0.
class FirebaseAnalyticsSink implements AnalyticsSink {
  new([FirebaseAnalytics? analytics])
    : _a = analytics ?? FirebaseAnalytics.instance;

  final FirebaseAnalytics _a;

  @override
  Future<void> log(String name, Map<String, Object> params) => _a.logEvent(
    name: name,
    parameters: {
      for (final e in params.entries)
        e.key: switch (e.value) {
          final bool b => b ? 1 : 0,
          final v => v,
        },
    },
  );

  @override
  Future<void> setEnabled(bool on) => _a.setAnalyticsCollectionEnabled(on);

  @override
  Future<void> setUserProperty(String name, String? value) =>
      _a.setUserProperty(name: name, value: value);
}
