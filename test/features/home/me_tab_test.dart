import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/app.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/home/presentation/me_tab.dart';
import 'package:petbridge/features/pet/presentation/pet_catalog.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';

const _aki = Me(
  id: 'me',
  onboarded: true,
  nickname: 'Aki',
  mbti: 'ENFP',
  petType: 'happy_shiba',
  nativeLang: 'ja',
  ageBand: '18_plus',
  tz: 'Asia/Tokyo',
);

void main() {
  late FakeSessionController session;

  setUp(() {
    session = FakeSessionController(const SessionReady(_aki));
  });

  Future<void> pump(
    WidgetTester tester, {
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
        GoRoute(
          path: Routes.settings,
          builder: (_, _) => const Text('SETTINGS'),
        ),
        GoRoute(
          path: Routes.nativeLanguage,
          builder: (_, _) => const Text('NATIVE'),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sessionControllerProvider.overrideWith(() => session)],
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

  testWidgets('the card shows the pet, nickname, MBTI, pet name and intro', (
    tester,
  ) async {
    await pump(tester);
    expect(find.byKey(const Key('me-card')), findsOneWidget);
    expect(find.text('Aki'), findsOneWidget);
    expect(find.text('ENFP'), findsOneWidget);
    expect(find.text(petName(en, 'happy_shiba')), findsOneWidget);
    expect(find.text(petIntro(en, 'happy_shiba')), findsOneWidget);
  });

  testWidgets('the intro shows three lines until the card is tapped', (
    tester,
  ) async {
    await pump(tester);
    Text intro() => tester.widget<Text>(find.text(petIntro(en, 'happy_shiba')));
    expect(intro().maxLines, 3);
    await tester.tap(find.byKey(const Key('me-card')));
    await tester.pumpAndSettle();
    expect(intro().maxLines, isNull);
  });

  testWidgets('profile rows show age band and time zone', (tester) async {
    await pump(tester);
    expect(find.text(en.me_group_profile), findsOneWidget);
    expect(find.text(en.me_age_band), findsOneWidget);
    expect(find.text(en.onb_age_adult), findsOneWidget);
    expect(find.text(en.me_time_zone), findsOneWidget);
    expect(find.text('Asia/Tokyo'), findsOneWidget);
  });

  testWidgets('missing fields hide their rows', (tester) async {
    session = FakeSessionController(
      const SessionReady(Me(id: 'me', onboarded: true, nativeLang: 'ja')),
    );
    await pump(tester);
    expect(find.text(en.me_age_band), findsNothing);
    expect(find.text(en.me_time_zone), findsNothing);
    expect(find.text(en.settings_native_language), findsOneWidget);
  });

  testWidgets('the gear opens settings', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip(en.settings_title));
    await tester.pumpAndSettle();
    expect(find.text('SETTINGS'), findsOneWidget);
  });

  testWidgets('settings rows are not here', (tester) async {
    await pump(tester);
    expect(find.text(en.common_logout), findsNothing);
    expect(find.text(en.settings_ui_language), findsNothing);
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

  testWidgets('the page fits a phone in every locale', (tester) async {
    session = FakeSessionController(
      SessionReady(
        Me(
          id: 'me',
          onboarded: true,
          nickname: 'A very long nickname here',
          mbti: 'ENFP',
          petType: 'happy_shiba',
          nativeLang: 'zh-Hant',
          ageBand: '13_17',
          tz: 'America/Argentina/Buenos_Aires',
          nativeLangNextChangeAt: DateTime.utc(2027, 12, 13, 12),
        ),
      ),
    );
    for (final locale in AppLocalizations.supportedLocales) {
      await pump(tester, width: 360, locale: locale);
      expect(tester.takeException(), isNull, reason: '$locale');
    }
  });
}
