import 'package:petbridge/core/analytics/analytics.dart';

/// Records what reaches the SDK.
class RecordingAnalyticsSink implements AnalyticsSink {
  final logged = <(String, Map<String, Object>)>[];
  final enabledCalls = <bool>[];
  final userProperties = <String, String?>{};

  @override
  Future<void> log(String name, Map<String, Object> params) async =>
      logged.add((name, params));

  @override
  Future<void> setEnabled(bool on) async => enabledCalls.add(on);

  @override
  Future<void> setUserProperty(String name, String? value) async =>
      userProperties[name] = value;
}

/// An [Analytics] whose [events] are every event feature code logged
/// (whether or not the switch let it through).
class FakeAnalytics extends Analytics {
  new({bool enabled = true}) : this._(RecordingAnalyticsSink(), enabled);

  new _(this.sink, bool enabled) : super(sink, enabled: enabled);

  final RecordingAnalyticsSink sink;
  final events = <AnalyticsEvent>[];

  /// Names of [events], in order.
  List<String> get names => [for (final e in events) e.name];

  @override
  void log(AnalyticsEvent event) {
    events.add(event);
    super.log(event);
  }
}
