import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/app.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/shared/widgets/error_fallback.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('says something went wrong and goes home', (tester) async {
    final router = GoRouter(
      initialLocation: '/broken',
      routes: [
        GoRoute(path: '/home', builder: (_, _) => const Text('home-page')),
        GoRoute(path: '/broken', builder: (_, _) => const ErrorFallback()),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(en.error_fallback_title), findsOneWidget);
    await tester.tap(find.byKey(const Key('error-fallback-home')));
    await tester.pumpAndSettle();

    expect(find.text('home-page'), findsOneWidget);
  });

  testWidgets('still renders with no localizations or router', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: ErrorFallback(),
      ),
    );

    expect(find.text('Something went wrong here'), findsOneWidget);
    expect(find.byKey(const Key('error-fallback-home')), findsNothing);
  });
}
