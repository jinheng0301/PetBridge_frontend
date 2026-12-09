import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/app.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/config/legal_links.dart';
import 'package:petbridge/core/analytics/analytics.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/platform/open_link.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/onboarding/application/locale_resolver.dart';
import 'package:petbridge/features/push/data/push_platform.dart';
import 'package:petbridge/features/safety/data/safety_repository.dart';
import 'package:petbridge/features/settings/presentation/settings_page.dart';

import '../../helpers/fake_analytics.dart';
import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/push_overrides.dart';
import '../../helpers/widget_overrides.dart';
import '../push/fake_push_platform.dart';
import '../widget/fake_widget_io.dart';
import 'fake_export.dart';

void main() {
  late FakeSessionController session;
  late FakeSafetyRepository safety;
  late MockPrefsStore prefs;
  late List<Uri> opened;
  late bool openWorks;
  late FakePushPlatform platform;
  late FakeExportRepository export;
  late List<File> exported;
  late FakeWidgetCache widgetCache;
  late FakeWidgetSink widgetSink;
  late FakeAnalytics analytics;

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
    platform = FakePushPlatform();
    export = FakeExportRepository();
    exported = [];
    widgetCache = FakeWidgetCache()..raw = jsonEncode(snapshotJson());
    widgetSink = FakeWidgetSink();
    analytics = FakeAnalytics();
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
      initialLocation: Routes.settings,
      routes: [
        GoRoute(path: Routes.settings, builder: (_, _) => const SettingsPage()),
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
          analyticsProvider.overrideWithValue(analytics),
          ...pushOverrides(platform: platform, prefs: prefs),
          ...exportOverrides(export, exported),
          ...widgetOverrides(cache: widgetCache, sink: widgetSink),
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

  group('usage data switch', () {
    SwitchListTile row(WidgetTester tester) => tester.widget<SwitchListTile>(
      find.byKey(const Key('settings-analytics')),
    );

    testWidgets('defaults on', (tester) async {
      await pump(tester);
      expect(find.text(en.settings_analytics), findsOneWidget);
      expect(find.text(en.settings_analytics_desc), findsOneWidget);
      expect(row(tester).value, isTrue);
    });

    testWidgets('turning it off stores it and stops events', (tester) async {
      await pump(tester);
      await tester.scrollUntilVisible(
        find.byKey(const Key('settings-analytics')),
        200,
      );
      await tester.tap(find.byKey(const Key('settings-analytics')));
      await tester.pumpAndSettle();

      expect(row(tester).value, isFalse);
      expect(await prefs.analyticsEnabled(), isFalse);
      expect(analytics.sink.enabledCalls, [false]);
      expect(analytics.enabled, isFalse);
    });
  });

  group('widget privacy switch', () {
    SwitchListTile row(WidgetTester tester) => tester.widget<SwitchListTile>(
      find.byKey(const Key('settings-widget-privacy')),
    );

    testWidgets('defaults off', (tester) async {
      await pump(tester);
      expect(find.text(en.settings_widget_privacy), findsOneWidget);
      expect(find.text(en.settings_widget_privacy_desc), findsOneWidget);
      expect(row(tester).value, isFalse);
    });

    testWidgets('turning it on stores it and redraws the widget', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.byKey(const Key('settings-widget-privacy')));
      await tester.pumpAndSettle();
      expect(row(tester).value, isTrue);
      expect(await prefs.widgetPrivacy(), isTrue);
      // The widget speaks the app's UI language (here the session's, ja).
      final names = widgetSink.last.rooms.single.members.map((m) => m.name);
      expect(names, [
        lookupAppLocalizations(localeFromTag('ja')).widget_name_hidden,
      ]);
    });

    testWidgets('fits in every language', (tester) async {
      for (final tag in kAppLanguageTags) {
        await pump(tester, width: 320, locale: localeFromTag(tag));
        expect(tester.takeException(), isNull, reason: tag);
      }
    });
  });

  group('push switch', () {
    SwitchListTile row(WidgetTester tester) =>
        tester.widget<SwitchListTile>(find.byKey(const Key('settings-push')));

    testWidgets('on when allowed', (tester) async {
      await pump(tester);
      expect(find.text(en.settings_group_notifications), findsOneWidget);
      expect(row(tester).value, isTrue);
      expect(find.text(en.settings_push_blocked), findsNothing);
    });

    testWidgets('turning it off stores it', (tester) async {
      await pump(tester);
      await tester.tap(find.byKey(const Key('settings-push')));
      await tester.pumpAndSettle();
      expect(row(tester).value, isFalse);
      expect(await prefs.pushEnabled(), isFalse);
    });

    testWidgets('blocked by the system offers the system settings', (
      tester,
    ) async {
      platform.current = PushPermission.permanentlyDenied;
      await pump(tester);
      expect(row(tester).value, isFalse);
      expect(find.text(en.settings_push_blocked), findsOneWidget);
      await tester.tap(find.text(en.settings_push_open_system));
      await tester.pumpAndSettle();
      expect(platform.settingsOpened, 1);
    });
  });

  group('export', () {
    testWidgets('shows progress, ignores a second tap, then shares', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.text(en.settings_export));
      await tester.pump();
      expect(find.byKey(const Key('export-progress')), findsOneWidget);
      await tester.tap(find.text(en.settings_export));
      await tester.pump();
      expect(export.calls, 1);

      final file = File('x.json');
      export.gate.complete(file);
      await tester.pumpAndSettle();
      expect(exported, [file]);
      expect(find.byKey(const Key('export-progress')), findsNothing);
    });

    testWidgets('busy says so', (tester) async {
      await pump(tester);
      await tester.tap(find.text(en.settings_export));
      await tester.pump();
      export.gate.completeError(const AppFailure('NOT_READY', status: 503));
      await tester.pumpAndSettle();
      expect(find.text(en.export_busy), findsOneWidget);
    });

    testWidgets('hourly limit says so', (tester) async {
      await pump(tester);
      await tester.tap(find.text(en.settings_export));
      await tester.pump();
      export.gate.completeError(
        const AppFailure(
          'RATE_LIMITED',
          status: 429,
          details: {'reason': 'export_hourly'},
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(en.export_hourly), findsOneWidget);
    });

    testWidgets('other failures say try again', (tester) async {
      await pump(tester);
      await tester.tap(find.text(en.settings_export));
      await tester.pump();
      export.gate.completeError(const AppFailure('EXPORT_INCOMPLETE'));
      await tester.pumpAndSettle();
      expect(find.text(en.export_failed), findsOneWidget);
    });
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

  testWidgets('no native language row here', (tester) async {
    await pump(tester);
    expect(find.text(en.settings_native_language), findsNothing);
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
