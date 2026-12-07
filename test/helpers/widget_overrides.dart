import 'package:flutter_riverpod/misc.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/storage/prefs_store.dart';
import 'package:petbridge/features/onboarding/application/ui_locale.dart';
import 'package:petbridge/features/widget/application/widget_driver.dart';
import 'package:petbridge/features/widget/application/widget_sync.dart';

import '../features/widget/fake_widget_io.dart';

/// Home screen widget wiring for tests that build the whole app: no
/// network, no platform channel, nothing on disk.
List<Override> widgetOverrides({
  FakeWidgetSource? source,
  FakeWidgetCache? cache,
  FakeWidgetSink? sink,
}) => [
  widgetTouchesProvider.overrideWithValue(const Stream.empty()),
  widgetSyncProvider.overrideWith(
    (ref) => WidgetSync(
      source: source ?? FakeWidgetSource(),
      cache: cache ?? FakeWidgetCache(),
      sink: sink ?? FakeWidgetSink(),
      privacy: () => ref.read(prefsStoreProvider).widgetPrivacy(),
      l10n: () => lookupAppLocalizations(ref.read(uiLocaleProvider)),
      localeTag: () => 'en',
      now: DateTime.now,
    ),
  ),
];
