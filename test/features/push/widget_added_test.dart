import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/analytics/analytics.dart';
import 'package:petbridge/features/push/application/widget_added.dart';

import '../../helpers/fake_analytics.dart';
import '../../helpers/fakes.dart';

void main() {
  late FakeAnalytics analytics;
  setUp(() => analytics = FakeAnalytics());

  test('false then true logs widget_added once', () async {
    final prefs = stubPrefs();
    await trackWidgetInstalled(prefs, analytics, installed: false);
    await trackWidgetInstalled(prefs, analytics, installed: true);
    await trackWidgetInstalled(prefs, analytics, installed: true);

    expect(analytics.events, [const AnalyticsEvent.widgetAdded()]);
  });

  test('the first check only sets the baseline', () async {
    final prefs = stubPrefs();
    await trackWidgetInstalled(prefs, analytics, installed: true);

    expect(analytics.events, isEmpty);
  });

  test('removing it logs nothing', () async {
    final prefs = stubPrefs();
    await trackWidgetInstalled(prefs, analytics, installed: true);
    await trackWidgetInstalled(prefs, analytics, installed: false);

    expect(analytics.events, isEmpty);
  });

  test('added while the app was closed counts at the next check', () async {
    final prefs = stubPrefs();
    await trackWidgetInstalled(prefs, analytics, installed: false);
    // A new run: nothing in memory, the last state comes from prefs.
    await trackWidgetInstalled(prefs, FakeAnalytics(), installed: false);
    final next = FakeAnalytics();
    await trackWidgetInstalled(prefs, next, installed: true);

    expect(next.events, [const AnalyticsEvent.widgetAdded()]);
  });
}
