import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/app.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/room/application/room_live.dart';
import 'package:petbridge/features/room/presentation/energy_row.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('progressFraction', () {
    test('is energy over the next threshold', () {
      expect(
        progressFraction(
          const RoomProgress(energyTotal: 95, nextThreshold: 140),
        ),
        closeTo(95 / 140, 1e-9),
      );
      expect(
        progressFraction(const RoomProgress(energyTotal: 0, nextThreshold: 10)),
        0,
      );
    });

    test('is full once everything is unlocked', () {
      expect(progressFraction(const RoomProgress(energyTotal: 1420)), 1);
    });
  });

  late int checkIns;
  late int opens;

  setUp(() {
    checkIns = 0;
    opens = 0;
  });

  Future<void> pump(
    WidgetTester tester, {
    RoomProgress progress = const RoomProgress(
      energyTotal: 95,
      nextThreshold: 140,
    ),
    bool checkedIn = false,
    bool busy = false,
  }) => pumpLocalized(
    tester,
    Scaffold(
      body: EnergyRow(
        progress: progress,
        checkedIn: checkedIn,
        busy: busy,
        onCheckIn: () => checkIns++,
        onOpenDecor: () => opens++,
      ),
    ),
  );

  Finder button() => find.byKey(const Key('room-checkin'));

  testWidgets('shows energy over the next threshold', (tester) async {
    await pump(tester);
    expect(find.text('95/140 ›'), findsOneWidget);
    expect(find.text(en.room_checkin), findsOneWidget);
    expect(
      find.bySemanticsLabel(en.room_energy_semantics(95, 140)),
      findsOneWidget,
    );

    await tester.tap(button());
    expect(checkIns, 1);
    await tester.tap(find.byKey(const Key('room-energy')));
    expect(opens, 1);
  });

  testWidgets('all unlocked shows the total with a check', (tester) async {
    await pump(tester, progress: const RoomProgress(energyTotal: 1420));
    expect(find.text('1420 ✓ ›'), findsOneWidget);
    expect(
      find.bySemanticsLabel(en.room_energy_semantics_all(1420)),
      findsOneWidget,
    );
  });

  testWidgets('checked in greys the button out', (tester) async {
    await pump(tester, checkedIn: true);
    expect(find.text(en.room_checked_in), findsOneWidget);
    await tester.tap(button());
    expect(checkIns, 0);
  });

  testWidgets('busy shows a spinner and ignores taps', (tester) async {
    // A spinner never settles: pump by hand.
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: EnergyRow(
            progress: const RoomProgress(energyTotal: 95, nextThreshold: 140),
            checkedIn: false,
            busy: true,
            onCheckIn: () => checkIns++,
            onOpenDecor: () => opens++,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(button(), warnIfMissed: false);
    expect(checkIns, 0);
  });

  testWidgets('targets are at least 48 high', (tester) async {
    await pump(tester);
    expect(tester.getSize(button()).height, greaterThanOrEqualTo(48));
    expect(
      tester.getSize(find.byKey(const Key('room-energy'))).height,
      greaterThanOrEqualTo(48),
    );
  });
}
