import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/app.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/storage/prefs_store.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/onboarding/application/ui_locale.dart';
import 'package:petbridge/features/settings/presentation/native_language_page.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeSessionController session;

  FakeSessionController ready({DateTime? next}) => FakeSessionController(
    SessionReady(
      Me(
        id: 'me',
        onboarded: true,
        nativeLang: 'ja',
        nativeLangNextChangeAt: next,
      ),
    ),
  );

  setUp(() => session = ready());

  /// Opens the page on top of a "ME" page, so popping is visible.
  Future<ProviderContainer> pump(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: Routes.homeMe,
      routes: [
        GoRoute(path: Routes.homeMe, builder: (_, _) => const Text('ME')),
        GoRoute(
          path: Routes.nativeLanguage,
          builder: (_, _) => const NativeLanguagePage(),
        ),
      ],
    );
    final container = ProviderContainer(
      overrides: [
        sessionControllerProvider.overrideWith(() => session),
        prefsStoreProvider.overrideWithValue(stubPrefs()),
      ],
    );
    addTearDown(container.dispose);
    // Keep the UI language alive and loaded, as the app does.
    container.listen(uiLocaleProvider, (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    unawaited(router.push(Routes.nativeLanguage));
    await tester.pumpAndSettle();
    return container;
  }

  Finder row(String tag) => find.byKey(Key('native-lang-$tag'));

  testWidgets('lists the five languages with the current one checked', (
    tester,
  ) async {
    await pump(tester);
    for (final tag in ['en', 'zh-Hans', 'zh-Hant', 'ja', 'ko']) {
      expect(row(tag), findsOneWidget);
    }
    expect(
      find.descendant(of: row('ja'), matching: find.byIcon(Icons.check)),
      findsOneWidget,
    );
    expect(find.text(en.settings_native_language_hint), findsOneWidget);
  });

  testWidgets('a new language asks first, then changes and goes back', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(row('ko'));
    await tester.pumpAndSettle();
    expect(find.text(en.native_language_confirm_title('한국어')), findsOneWidget);

    await tester.tap(find.text(en.native_language_confirm_ok));
    await tester.pumpAndSettle();

    expect(session.calls, ['changeNativeLang:ko']);
    expect(find.text('ME'), findsOneWidget);
  });

  testWidgets('cancel does not change anything', (tester) async {
    await pump(tester);
    await tester.tap(row('ko'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.text(
        MaterialLocalizations.of(tester.element(find.byType(AlertDialog)))
            .cancelButtonLabel,
      ),
    );
    await tester.pumpAndSettle();
    expect(session.calls, isEmpty);
    expect(find.byType(NativeLanguagePage), findsOneWidget);
  });

  testWidgets('the current language does nothing', (tester) async {
    await pump(tester);
    await tester.tap(row('ja'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(session.calls, isEmpty);
  });

  testWidgets('cooldown makes the page read-only', (tester) async {
    session = ready(next: DateTime.utc(2027, 1, 3, 12));
    await pump(tester);
    expect(
      find.text(en.settings_native_language_next('Jan 3, 2027')),
      findsOneWidget,
    );
    await tester.tap(row('ko'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(session.calls, isEmpty);
  });

  testWidgets('a cooldown refusal says so and reloads the profile', (
    tester,
  ) async {
    session.nativeLangError = const AppFailure(
      'NATIVE_LANG_COOLDOWN',
      details: {'next_change_at': '2027-01-03T12:00:00Z'},
    );
    await pump(tester);
    await tester.tap(row('ko'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.native_language_confirm_ok));
    await tester.pumpAndSettle();

    expect(
      find.text(en.err_NATIVE_LANG_COOLDOWN('Jan 3, 2027')),
      findsOneWidget,
    );
    expect(session.calls, ['changeNativeLang:ko', 'refreshMe']);
    expect(find.byType(NativeLanguagePage), findsOneWidget);
  });

  testWidgets('another failure only says so', (tester) async {
    session.nativeLangError = const AppFailure('NETWORK');
    await pump(tester);
    await tester.tap(row('ko'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.native_language_confirm_ok));
    await tester.pumpAndSettle();

    expect(find.text(en.err_NETWORK), findsOneWidget);
    expect(session.calls, ['changeNativeLang:ko']);
  });

  testWidgets('the UI language stays as it was', (tester) async {
    final c = await pump(tester);
    final before = c.read(uiLocaleProvider);
    await tester.tap(row('ko'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.native_language_confirm_ok));
    await tester.pumpAndSettle();
    expect(c.read(uiLocaleProvider), before);
  });
}
