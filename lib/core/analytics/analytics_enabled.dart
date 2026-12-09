import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/core/analytics/analytics.dart';
import 'package:petbridge/core/storage/prefs_store.dart';

/// The "share usage data" switch: on by default, a setting of this device,
/// kept across logouts (F6 spec 6.4). Its stored value was read at startup.
class AnalyticsEnabled extends Notifier<bool> {
  @override
  bool build() => ref.read(analyticsProvider).enabled;

  Future<void> set(bool on) async {
    state = on;
    await ref.read(analyticsProvider).setEnabled(on);
    await ref.read(prefsStoreProvider).setAnalyticsEnabled(on);
  }
}

final analyticsEnabledProvider = NotifierProvider<AnalyticsEnabled, bool>(
  AnalyticsEnabled.new,
);
