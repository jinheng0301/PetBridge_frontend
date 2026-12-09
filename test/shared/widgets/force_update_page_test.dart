import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/app.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/dio_client.dart';
import 'package:petbridge/core/platform/open_link.dart';
import 'package:petbridge/core/storage/secure_store.dart';
import 'package:petbridge/core/upgrade_required.dart';
import 'package:petbridge/features/auth/presentation/login_page.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/shared/widgets/force_update_page.dart';

import '../../core/network/fake_adapter.dart';
import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/push_overrides.dart';
import '../../helpers/widget_overrides.dart';

void main() {
  group('ForceUpdatePage', () {
    testWidgets('opens the store app first', (tester) async {
      final opened = <Uri>[];
      await pumpLocalized(
        tester,
        const ForceUpdatePage(),
        overrides: [
          openLinkProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return true;
          }),
        ],
      );

      expect(find.text(en.update_title), findsOneWidget);
      await tester.tap(find.byKey(const Key('force-update-button')));
      await tester.pump();

      expect(opened, [
        Uri.parse('market://details?id=io.github.jinheng0301.petbridge'),
      ]);
    });

    testWidgets('falls back to the web page', (tester) async {
      final opened = <Uri>[];
      await pumpLocalized(
        tester,
        const ForceUpdatePage(),
        overrides: [
          openLinkProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return uri.scheme == 'https';
          }),
        ],
      );

      await tester.tap(find.byKey(const Key('force-update-button')));
      await tester.pump();

      expect(opened.map((u) => u.scheme), ['market', 'https']);
      expect(
        opened.last.toString(),
        'https://play.google.com/store/apps/details?id=io.github.jinheng0301.petbridge',
      );
    });
  });

  group('UpgradeGate', () {
    Future<ProviderContainer> pumpGate(WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [openLinkProvider.overrideWithValue((_) async => true)],
          child: MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            builder: (context, child) => UpgradeGate(child: child!),
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => AlertDialog(
                      actions: [
                        TextButton(
                          onPressed: () {},
                          child: const Text('dialog-ok'),
                        ),
                      ],
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      return ProviderScope.containerOf(tester.element(find.text('open')));
    }

    testWidgets('shows only the app until triggered', (tester) async {
      final c = await pumpGate(tester);
      expect(find.text(en.update_title), findsNothing);

      c.read(upgradeRequiredProvider.notifier).trigger();
      await tester.pump();

      expect(find.text(en.update_title), findsOneWidget);
      // The app underneath no longer takes taps.
      expect(find.text('open').hitTestable(), findsNothing);
    });

    testWidgets('screen readers do not read what is underneath', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      List<String> labels() {
        final out = <String>[];
        void visit(SemanticsNode n) {
          if (n.label.isNotEmpty) out.add(n.label);
          n.visitChildren((c) {
            visit(c);
            return true;
          });
        }

        visit(
          tester
              .binding
              .renderViews
              .first
              .owner!
              .semanticsOwner!
              .rootSemanticsNode!,
        );
        return out;
      }

      final c = await pumpGate(tester);
      expect(labels(), contains('open'));

      c.read(upgradeRequiredProvider.notifier).trigger();
      await tester.pump();

      expect(labels(), isNot(contains('open')));
      expect(labels(), contains(en.update_title));
      handle.dispose();
    });

    testWidgets('covers an open dialog', (tester) async {
      final c = await pumpGate(tester);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('dialog-ok').hitTestable(), findsOneWidget);

      c.read(upgradeRequiredProvider.notifier).trigger();
      await tester.pump();

      expect(find.text('dialog-ok').hitTestable(), findsNothing);
      expect(
        find.byKey(const Key('force-update-button')).hitTestable(),
        findsOneWidget,
      );
    });

    testWidgets('the back button does not remove it', (tester) async {
      final c = await pumpGate(tester);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      c.read(upgradeRequiredProvider.notifier).trigger();
      await tester.pump();

      // Back may pop what is hidden underneath (or close the app at the
      // root), but never uncovers the app.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text(en.update_title), findsOneWidget);
      expect(find.text('open').hitTestable(), findsNothing);
    });
  });

  testWidgets('a 426 on the login page shows it over the whole app', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          secureStoreProvider.overrideWithValue(MemorySecureStore()),
          wsClientProvider.overrideWithValue(null),
          ...widgetOverrides(),
          ...pushOverrides(),
        ],
        child: const PetBridgeApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(PetBridgeApp)),
    );
    final dio = container.read(dioProvider)
      ..httpClientAdapter = FakeAdapter(
        (_) async => ResponseBody.fromString(
          jsonEncode({
            'error': {
              'code': 'UPGRADE_REQUIRED',
              'message': 'x',
              'request_id': 'r',
            },
          }),
          426,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      );
    await tester.runAsync(
      () => dio
          .post<Object?>('/api/v1/auth/login/dev')
          .catchError(
            (Object _) => Response<Object?>(requestOptions: RequestOptions()),
          ),
    );
    await tester.pump();

    expect(find.text(en.update_title), findsOneWidget);
    expect(find.byType(LoginPage).hitTestable(), findsNothing);
  });
}
