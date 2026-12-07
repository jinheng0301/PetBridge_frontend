import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/core/storage/prefs_store.dart';
import 'package:petbridge/features/widget/application/widget_driver.dart';

/// Widget privacy mode (spec 6.7): a setting of this device, off by default,
/// kept across logouts.
class WidgetPrivacy extends AsyncNotifier<bool> {
  @override
  Future<bool> build() => ref.read(prefsStoreProvider).widgetPrivacy();

  /// Stores [on], then redraws the widget from its cache (no request).
  Future<void> set(bool on) async {
    state = AsyncData(on);
    await ref.read(prefsStoreProvider).setWidgetPrivacy(on);
    await ref.read(widgetSyncProvider).rerender();
  }
}

final widgetPrivacyProvider = AsyncNotifierProvider<WidgetPrivacy, bool>(
  WidgetPrivacy.new,
);
