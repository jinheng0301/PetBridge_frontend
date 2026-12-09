import 'package:petbridge/core/analytics/analytics.dart';
import 'package:petbridge/core/storage/prefs_store.dart';

/// Logs `widget_added` when a home screen widget is there now and was not
/// at the last check, even one made in an earlier run (F6 spec 6.4). The
/// first check ever only records what it found.
Future<void> trackWidgetInstalled(
  PrefsStore prefs,
  Analytics analytics, {
  required bool installed,
}) async {
  final seen = await prefs.widgetInstalledSeen();
  if (seen == installed) return;
  if (seen == false && installed) {
    analytics.log(const AnalyticsEvent.widgetAdded());
  }
  await prefs.setWidgetInstalledSeen(installed);
}
