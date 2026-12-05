import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/auth/presentation/come_back_page.dart';
import 'package:petbridge/features/pet/presentation/pet_view.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';
import '../settings/fake_export.dart';

void main() {
  final now = DateTime.utc(2026, 12, 2, 8);
  late FakeSessionController session;
  late DateTime clock;
  late FakeExportRepository export;
  late List<File> exported;

  setUp(() {
    clock = now;
    export = FakeExportRepository();
    exported = [];
    session = FakeSessionController(
      SessionPendingDeletion(
        const Me(id: 'u1', onboarded: true, petType: 'happy_shiba'),
        now.add(const Duration(days: 2, hours: 14, minutes: 59)),
      ),
    );
  });

  Future<void> pump(WidgetTester tester) async {
    await pumpLocalized(
      tester,
      const ComeBackPage(),
      overrides: [
        sessionControllerProvider.overrideWith(() => session),
        clockProvider.overrideWithValue(() => clock),
        ...exportOverrides(export, exported),
      ],
    );
  }

  group('comeBackRemaining', () {
    test('days and hours, hours rounded down', () {
      expect(
        comeBackRemaining(en, const Duration(days: 2, hours: 14, minutes: 59)),
        en.account_comeback_left(2, 14),
      );
    });

    test('under an hour', () {
      expect(
        comeBackRemaining(en, const Duration(minutes: 30)),
        en.account_comeback_under_hour,
      );
    });

    test('zero or past is due', () {
      expect(comeBackRemaining(en, Duration.zero), en.account_comeback_due);
      expect(
        comeBackRemaining(en, const Duration(minutes: -5)),
        en.account_comeback_due,
      );
    });
  });

  testWidgets('shows the title, a sleeping pet and both buttons', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text(en.account_comeback_title), findsOneWidget);
    expect(find.text(en.account_comeback_left(2, 14)), findsOneWidget);
    final pet = tester.widget<PetView>(find.byType(PetView));
    expect(pet.pose, PetPose.sleep);
    expect(find.byKey(const Key('come-back-restore')), findsOneWidget);
    expect(find.byKey(const Key('come-back-leave')), findsOneWidget);
  });

  testWidgets('the countdown refreshes every minute', (tester) async {
    await pump(tester);

    clock = now.add(const Duration(hours: 1));
    await tester.pump(const Duration(minutes: 1));

    expect(find.text(en.account_comeback_left(2, 13)), findsOneWidget);
  });

  testWidgets('restore calls the controller', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(const Key('come-back-restore')));
    await tester.pump();

    expect(session.calls, ['restore']);
  });

  testWidgets('429 disables restore until Retry-After passes', (tester) async {
    session.accountError = const AppFailure(
      'RATE_LIMITED',
      status: 429,
      details: {'retry_after_seconds': 30},
    );
    await pump(tester);

    await tester.tap(find.byKey(const Key('come-back-restore')));
    await tester.pump();

    expect(find.text(en.account_too_often), findsOneWidget);
    FilledButton button() =>
        tester.widget(find.byKey(const Key('come-back-restore')));
    expect(button().onPressed, isNull);

    await tester.pump(const Duration(seconds: 31));
    expect(button().onPressed, isNotNull);
  });

  testWidgets('leave asks first and only then logs out', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(const Key('come-back-leave')));
    await tester.pumpAndSettle();
    expect(find.text(en.account_leave_confirm), findsOneWidget);
    await tester.tap(find.text(en.common_cancel));
    await tester.pumpAndSettle();
    expect(session.calls, isEmpty);

    await tester.tap(find.byKey(const Key('come-back-leave')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('come-back-leave-confirm')));
    await tester.pumpAndSettle();
    expect(session.calls, ['logout']);
  });

  testWidgets('the page offers to export the data', (tester) async {
    await pump(tester);
    await tester.tap(find.text(en.settings_export));
    await tester.pump();
    final file = File('x.json');
    export.gate.complete(file);
    await tester.pumpAndSettle();
    expect(exported, [file]);
  });
}
