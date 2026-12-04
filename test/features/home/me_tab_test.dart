import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/app.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/config/legal_links.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/platform/open_link.dart';
import 'package:petbridge/core/storage/prefs_store.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/home/presentation/me_tab.dart';
import 'package:petbridge/features/pet/presentation/pet_catalog.dart';
import 'package:petbridge/features/safety/data/safety_repository.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeSessionController session;
  late FakeSafetyRepository safety;
  late MockPrefsStore prefs;
  late List<Uri> opened;
  late bool openWorks;

  setUp(() {
    session = FakeSessionController(
      const SessionReady(
        Me(
          id: 'me',
          onboarded: true,
          nickname: 'Aki',
          mbti: 'ENFP',
          petType: 'happy_shiba',
          nativeLang: 'ja',
        ),
      ),
    );
    safety = FakeSafetyRepository()
      ..blocked.addAll([
        BlockedPerson(userId: 'a', blockedAt: DateTime.utc(2026, 12)),
        BlockedPerson(userId: 'b', blockedAt: DateTime.utc(2026, 11)),
      ]);
    prefs = stubPrefs();
    opened = [];
    openWorks = true;
  });

  Future<void> pump(
    WidgetTester tester, {
    String privacy = 'https://p',
    String terms = 'https://t',
    double width = 1080,
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = Size(width, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: Routes.homeMe,
      routes: [
        GoRoute(path: Routes.homeMe, builder: (_, _) => const MeTab()),
        GoRoute(path: Routes.blocks, builder: (_, _) => const Text('BLOCKS')),
        GoRoute(
          path: Routes.nativeLanguage,
          builder: (_, _) => const Text('NATIVE'),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionControllerProvider.overrideWith(() => session),
          safetyRepositoryProvider.overrideWithValue(safety),
          prefsStoreProvider.overrideWithValue(prefs),
          legalLinksProvider.overrideWithValue((
            privacy: privacy,
            terms: terms,
          )),
          openLinkProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return openWorks;
          }),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the header shows the nickname, MBTI and pet', (tester) async {
    await pump(tester);
    expect(find.text('Aki'), findsOneWidget);
    expect(find.text('ENFP · ${petName(en, 'happy_shiba')}'), findsOneWidget);
  });

  testWidgets('native language row opens its page', (tester) async {
    await pump(tester);
    expect(
      find.descendant(
        of: find.ancestor(
          of: find.text(en.settings_native_language),
          matching: find.byType(ListTile),
        ),
        matching: find.text('日本語 ›'),
      ),
      findsOneWidget,
    );
    expect(find.textContaining(en.settings_coming_soon), findsNothing);
    await tester.tap(find.text(en.settings_native_language));
    await tester.pumpAndSettle();
    expect(find.text('NATIVE'), findsOneWidget);
  });

  testWidgets('native language row shows the cooldown date', (tester) async {
    session = FakeSessionController(
      SessionReady(
        Me(
          id: 'me',
          onboarded: true,
          nativeLang: 'zh-Hant',
          nativeLangNextChangeAt: DateTime.utc(2027, 12, 13, 12),
        ),
      ),
    );
    await pump(tester);
    expect(
      find.text(en.settings_native_language_next('Dec 13, 2027')),
      findsOneWidget,
    );
    expect(find.text('繁體中文 ›'), findsWidgets);
  });

  testWidgets('cooldown row fits a phone in every locale', (tester) async {
    session = FakeSessionController(
      SessionReady(
        Me(
          id: 'me',
          onboarded: true,
          nativeLang: 'zh-Hant',
          nativeLangNextChangeAt: DateTime.utc(2027, 12, 13, 12),
        ),
      ),
    );
    for (final locale in AppLocalizations.supportedLocales) {
      await pump(tester, width: 360, locale: locale);
      expect(tester.takeException(), isNull, reason: '$locale');
    }
  });

  testWidgets('the block list row shows how many', (tester) async {
    await pump(tester);
    expect(
      find.descendant(
        of: find.byKey(const Key('settings-blocks')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('settings-blocks')));
    await tester.pumpAndSettle();
    expect(find.text('BLOCKS'), findsOneWidget);
  });

  testWidgets('without links the legal rows are hidden', (tester) async {
    await pump(tester, privacy: '', terms: '');
    expect(find.text(en.settings_privacy), findsNothing);
    expect(find.text(en.settings_terms), findsNothing);
  });

  testWidgets('legal rows open their link; a failure says so', (tester) async {
    await pump(tester);
    await tester.tap(find.text(en.settings_privacy));
    await tester.pumpAndSettle();
    expect(opened, [Uri.parse('https://p')]);

    openWorks = false;
    await tester.tap(find.text(en.settings_terms));
    await tester.pumpAndSettle();
    expect(find.text(en.settings_link_failed), findsOneWidget);
  });

  testWidgets('the app language sheet switches and remembers it', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text(en.settings_ui_language));
    await tester.pumpAndSettle();
    for (final name in ['English', '简体中文', '繁體中文', '日本語', '한국어']) {
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text(name),
        ),
        findsOneWidget,
      );
    }
    await tester.tap(
      find.descendant(of: find.byType(BottomSheet), matching: find.text('한국어')),
    );
    await tester.pumpAndSettle();
    expect(await prefs.uiLocale(), 'ko');
  });

  testWidgets('logout asks first', (tester) async {
    await pump(tester);
    await tester.tap(find.text(en.common_logout));
    await tester.pumpAndSettle();
    expect(find.text(en.settings_logout_confirm), findsOneWidget);
    expect(session.calls, isEmpty);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(en.common_logout),
      ),
    );
    await tester.pumpAndSettle();
    expect(session.calls, ['logout']);
  });

  group('delete account', () {
    Future<void> openDialog(WidgetTester tester) async {
      await pump(tester);
      await tester.tap(find.text(en.settings_delete_account));
      await tester.pumpAndSettle();
    }

    testWidgets('explains the grace period and can be cancelled', (
      tester,
    ) async {
      await openDialog(tester);
      expect(find.text(en.account_delete_title), findsOneWidget);
      expect(find.text(en.account_delete_body), findsOneWidget);
      await tester.tap(find.text(en.account_think_again));
      await tester.pumpAndSettle();
      expect(session.calls, isEmpty);
    });

    testWidgets('delete calls the controller', (tester) async {
      await openDialog(tester);
      await tester.tap(find.text(en.account_delete_confirm));
      await tester.pumpAndSettle();
      expect(session.calls, ['deleteAccount']);
    });

    testWidgets('shows progress and blocks a second tap while deleting', (
      tester,
    ) async {
      session.deleteGate = Completer<void>();
      await openDialog(tester);
      await tester.tap(find.text(en.account_delete_confirm));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byKey(const Key('delete-progress')), findsOneWidget);
      // The progress dialog covers the page, so the row cannot be tapped.
      await tester.tap(
        find.text(en.settings_delete_account),
        warnIfMissed: false,
      );
      await tester.pump();
      expect(session.calls, ['deleteAccount']);

      session.deleteGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('delete-progress')), findsNothing);
    });

    testWidgets('too often says so', (tester) async {
      session.accountError = const AppFailure('RATE_LIMITED', status: 429);
      await openDialog(tester);
      await tester.tap(find.text(en.account_delete_confirm));
      await tester.pumpAndSettle();
      expect(find.text(en.account_too_often), findsOneWidget);
    });
  });
}
