import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/onboarding/application/ui_locale.dart';
import 'package:petbridge/features/push/data/push_platform.dart';

/// Starts Firebase and creates the notification channel, named in the UI
/// language at first start. Failures (no Play services, no
/// `google-services.json`) leave the app working without pushes.
final pushStartupProvider = FutureProvider<void>((ref) async {
  final name = lookupAppLocalizations(ref.read(uiLocaleProvider))
      .push_channel_name;
  try {
    await ref.read(pushPlatformProvider).init(channelName: name);
  } on Object catch (e) {
    debugPrint('push: init failed ($e)');
  }
});
