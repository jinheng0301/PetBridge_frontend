import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/core/analytics/analytics.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/onboarding/application/locale_resolver.dart';
import 'package:petbridge/features/onboarding/application/ui_locale.dart';

/// Analytics user properties (F6 spec 6.4): the UI language and the ready
/// user's native language, for splitting by market. No user id, no MBTI.
/// Kept alive by the root widget.
final analyticsUserPropsProvider = Provider<void>((ref) {
  final analytics = ref.watch(analyticsProvider);
  final uiLang = localeTag(ref.watch(uiLocaleProvider));
  final nativeLang = ref.watch(
    sessionControllerProvider.select(
      (s) => s is SessionReady ? s.me.nativeLang : null,
    ),
  );
  analytics
    ..setUserProperty('ui_lang', uiLang)
    ..setUserProperty('native_lang', nativeLang);
});
