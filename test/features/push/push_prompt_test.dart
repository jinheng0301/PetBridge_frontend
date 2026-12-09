import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/analytics/analytics.dart';
import 'package:petbridge/core/storage/install_id.dart';
import 'package:petbridge/core/storage/prefs_store.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/push/data/device_repository.dart';
import 'package:petbridge/features/push/data/push_platform.dart';
import 'package:petbridge/features/push/presentation/push_prompt.dart';

import '../../helpers/fake_analytics.dart';
import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';
import 'device_registrar_test.dart' show FakeDeviceRepository;
import 'fake_push_platform.dart';

class _Asker extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: Column(
      children: [
        TextButton(
          onPressed: () => maybeAskForPush(context, ref),
          child: const Text('ask'),
        ),
        TextButton(
          onPressed: () {
            unawaited(maybeAskForPush(context, ref));
            unawaited(maybeAskForPush(context, ref));
          },
          child: const Text('ask twice'),
        ),
      ],
    ),
  );
}

void main() {
  late FakePushPlatform platform;
  late MockPrefsStore prefs;
  late FakeAnalytics analytics;

  setUp(() {
    platform = FakePushPlatform(
      current: PushPermission.denied,
      onRequest: PushPermission.granted,
    );
    prefs = stubPrefs('en');
    analytics = FakeAnalytics();
  });

  Future<void> pump(WidgetTester tester) => pumpLocalized(
    tester,
    const _Asker(),
    overrides: [
      pushPlatformProvider.overrideWithValue(platform),
      analyticsProvider.overrideWithValue(analytics),
      prefsStoreProvider.overrideWithValue(prefs),
      deviceRepositoryProvider.overrideWithValue(FakeDeviceRepository()),
      installIdProvider.overrideWith((ref) async => 'install-1'),
      sessionControllerProvider.overrideWith(
        () => FakeSessionController(
          const SessionReady(
            Me(id: 'me', onboarded: true, petType: 'clever_fox'),
          ),
        ),
      ),
    ],
  );

  testWidgets('ok_requests_permission', (tester) async {
    await pump(tester);
    await tester.tap(find.text('ask'));
    await tester.pumpAndSettle();
    expect(find.text(en.push_prompt_title), findsOneWidget);
    expect(find.text(en.push_prompt_body), findsOneWidget);
    await tester.tap(find.text(en.push_prompt_ok));
    await tester.pumpAndSettle();
    expect(find.text(en.push_prompt_title), findsNothing);
    expect(platform.requests, 1);
    expect(await prefs.pushPromptShown(), isTrue);
    expect(analytics.events, [
      AnalyticsEvent.pushPermissionResult(granted: true),
    ]);
  });

  testWidgets('a refused system dialog is logged as not granted', (
    tester,
  ) async {
    platform = FakePushPlatform(
      current: PushPermission.denied,
      onRequest: PushPermission.denied,
    );
    await pump(tester);
    await tester.tap(find.text('ask'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.push_prompt_ok));
    await tester.pumpAndSettle();

    expect(analytics.events, [
      AnalyticsEvent.pushPermissionResult(granted: false),
    ]);
  });

  testWidgets('later_marks_shown_without_request', (tester) async {
    await pump(tester);
    await tester.tap(find.text('ask'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.push_prompt_later));
    await tester.pumpAndSettle();
    expect(platform.requests, 0);
    expect(await prefs.pushPromptShown(), isTrue);

    await tester.tap(find.text('ask'));
    await tester.pumpAndSettle();
    expect(find.text(en.push_prompt_title), findsNothing);
    expect(analytics.events, isEmpty);
  });

  testWidgets('shows_once', (tester) async {
    await pump(tester);
    await tester.tap(find.text('ask twice'));
    await tester.pumpAndSettle();
    expect(find.text(en.push_prompt_title), findsOneWidget);
    await tester.tap(find.text(en.push_prompt_later));
    await tester.pumpAndSettle();
  });

  testWidgets('already_granted_never_shows_and_marks_shown', (tester) async {
    platform.current = PushPermission.granted;
    await pump(tester);
    await tester.tap(find.text('ask'));
    await tester.pumpAndSettle();
    expect(find.text(en.push_prompt_title), findsNothing);
    expect(await prefs.pushPromptShown(), isTrue);
  });

  testWidgets('tap_outside_does_not_dismiss', (tester) async {
    await pump(tester);
    await tester.tap(find.text('ask'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text(en.push_prompt_title), findsOneWidget);
    await tester.tap(find.text(en.push_prompt_later));
    await tester.pumpAndSettle();
  });
}
