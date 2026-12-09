import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/app.dart';
import 'package:petbridge/core/analytics/analytics.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/room/application/room_view.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';
import 'package:petbridge/features/safety/application/blocks.dart';
import 'package:petbridge/features/safety/application/report_reason.dart';
import 'package:petbridge/features/safety/data/safety_repository.dart';
import 'package:petbridge/features/safety/presentation/report_page.dart';

import '../../helpers/fake_analytics.dart';
import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';

const _target = '0193a1b2-c3d4-7e5f-8a9b-0c1d2e3f4a5b';
const _room = '0193a1b2-c3d4-7e5f-8a9b-0c1d2e3f4a5c';
const _message = '0193a1b2-c3d4-7e5f-8a9b-0c1d2e3f4a5d';

void main() {
  late FakeSafetyRepository safety;
  late FakeAnalytics analytics;

  setUp(() {
    safety = FakeSafetyRepository();
    analytics = FakeAnalytics();
  });

  Future<void> pump(
    WidgetTester tester, {
    String target = _target,
    String? message = _message,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/start',
      routes: [
        GoRoute(
          path: '/start',
          builder: (_, _) => const Scaffold(body: Text('BEFORE')),
          routes: [
            GoRoute(
              path: 'report',
              builder: (_, _) => ReportPage(
                targetUserId: target,
                roomId: _room,
                messageId: message,
              ),
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          safetyRepositoryProvider.overrideWithValue(safety),
          analyticsProvider.overrideWithValue(analytics),
          readyUserIdProvider.overrideWith((_) => 'me'),
          roomViewProvider.overrideWith((ref, id) => null),
          blockEffectsProvider.overrideWithValue((
            dropMessages: (_) async {},
            restoreHistory: (_) async {},
          )),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    unawaited(router.push('/start/report'));
    await tester.pumpAndSettle();
  }

  Finder submit() => find.byKey(const Key('report-submit'));
  bool enabled(WidgetTester tester) =>
      tester.widget<FilledButton>(submit()).onPressed != null;

  testWidgets('the header names someone unknown and the message', (
    tester,
  ) async {
    await pump(tester);
    expect(
      find.text(en.safety_report_title(en.safety_someone)),
      findsOneWidget,
    );
    expect(find.text(en.safety_report_with_message), findsOneWidget);
  });

  testWidgets('submit needs a reason', (tester) async {
    await pump(tester);
    expect(enabled(tester), isFalse);

    await tester.tap(find.text(en.safety_reason_self_harm));
    await tester.pump();
    expect(enabled(tester), isTrue);

    await tester.tap(submit());
    await tester.pumpAndSettle();

    final r = safety.reports.single;
    expect(r.reason, ReportReason.selfHarm);
    expect(r.messageId, _message);
    expect(r.roomId, _room);
    expect(r.targetUserId, _target);
  });

  testWidgets('500 emoji fit, 501 do not', (tester) async {
    await pump(tester);
    await tester.tap(find.text(en.safety_reason_other));

    await tester.enterText(find.byType(TextField), '😀' * 500);
    await tester.pump();
    expect(find.text('500/500'), findsOneWidget);
    expect(enabled(tester), isTrue);

    await tester.enterText(find.byType(TextField), '😀' * 501);
    await tester.pump();
    expect(enabled(tester), isFalse);
  });

  testWidgets('success offers to block, and blocking closes the page', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text(en.safety_reason_spam));
    await tester.pump();
    await tester.tap(submit());
    await tester.pumpAndSettle();

    expect(find.text(en.safety_report_done_title), findsOneWidget);
    expect(find.text(en.safety_report_done_ask), findsOneWidget);
    await tester.tap(find.text(en.safety_block));
    await tester.pumpAndSettle();

    expect(safety.calls, ['report:$_target', 'block:$_target']);
    expect(find.text('BEFORE'), findsOneWidget);
    expect(analytics.events, [
      AnalyticsEvent.reportSubmitted(target: 'message', reason: 'spam'),
    ]);
  });

  testWidgets('reporting a person, not a message, says user', (tester) async {
    await pump(tester, message: null);
    await tester.tap(find.text(en.safety_reason_harassment));
    await tester.pump();
    await tester.tap(submit());
    await tester.pumpAndSettle();

    expect(analytics.events, [
      AnalyticsEvent.reportSubmitted(target: 'user', reason: 'harassment'),
    ]);
  });

  testWidgets('"not now" closes the page without blocking', (tester) async {
    await pump(tester);
    await tester.tap(find.text(en.safety_reason_spam));
    await tester.pump();
    await tester.tap(submit());
    await tester.pumpAndSettle();

    await tester.tap(find.text(en.safety_not_now));
    await tester.pumpAndSettle();

    expect(safety.calls, ['report:$_target']);
    expect(find.text('BEFORE'), findsOneWidget);
  });

  testWidgets('a failed block still closes the page', (tester) async {
    safety.blockError = const AppFailure('BLOCK_LIMIT', status: 409);
    await pump(tester);
    await tester.tap(find.text(en.safety_reason_spam));
    await tester.pump();
    await tester.tap(submit());
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.safety_block));
    await tester.pumpAndSettle();

    expect(find.text('BEFORE'), findsOneWidget);
    expect(find.text(en.err_BLOCK_LIMIT), findsOneWidget);
  });

  testWidgets('someone already blocked only gets an OK', (tester) async {
    safety.blocked.add(
      BlockedPerson(userId: _target, blockedAt: DateTime.utc(2026, 12)),
    );
    await pump(tester);
    await tester.tap(find.text(en.safety_reason_spam));
    await tester.pump();
    await tester.tap(submit());
    await tester.pumpAndSettle();

    expect(find.text(en.safety_report_done_body), findsOneWidget);
    expect(find.text(en.safety_block), findsNothing);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('BEFORE'), findsOneWidget);
  });

  testWidgets('the daily limit keeps the page and what was typed', (
    tester,
  ) async {
    safety.reportError = const AppFailure('RATE_LIMITED', status: 429);
    await pump(tester);
    await tester.tap(find.text(en.safety_reason_spam));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'note');
    await tester.tap(submit());
    await tester.pumpAndSettle();

    expect(find.text(en.safety_report_daily_limit), findsOneWidget);
    expect(find.text('note'), findsOneWidget);
    expect(enabled(tester), isTrue);
    expect(analytics.events, isEmpty);
  });

  testWidgets('a target that is not a UUID closes the page', (tester) async {
    await pump(tester, target: 'x');
    expect(find.text('BEFORE'), findsOneWidget);
  });
}
