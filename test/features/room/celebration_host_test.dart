import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/app.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/room/application/celebration.dart';
import 'package:petbridge/features/room/presentation/celebration_host.dart';

import '../../helpers/pump_app.dart';

void main() {
  late StreamController<Celebration> events;
  late List<CelebrationView> views;

  setUp(() {
    events = StreamController<Celebration>.broadcast();
    views = [];
  });

  tearDown(() => events.close());

  CelebrationView last() => views.last;
  Finder card() => find.byKey(const Key('unlock-card'));
  Finder dim() => find.byKey(const Key('unlock-dim'));

  /// Pumps the host over a 270×470 stand-in scene. [visible] can be
  /// changed later through the returned setter.
  Future<void Function(bool)> pump(
    WidgetTester tester, {
    bool visible = true,
    bool calm = false,
  }) async {
    var shown = visible;
    late StateSetter set;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: calm),
          child: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                set = setState;
                return Center(
                  child: SizedBox(
                    width: 270,
                    height: 470,
                    child: CelebrationHost(
                      celebrations: events.stream,
                      visible: shown,
                      builder: (_, view) {
                        views.add(view);
                        return const ColoredBox(color: Color(0xFFF6E4CC));
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    void setVisible(bool v) => set(() => shown = v);
    return setVisible;
  }

  Future<void> send(WidgetTester tester, Celebration c) async {
    events.add(c);
    await tester.pump();
    await tester.pump();
  }

  /// Lets every card and snackbar run out.
  Future<void> drain(WidgetTester tester) async {
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  testWidgets('self check-in hops, throws confetti and toasts', (tester) async {
    await pump(tester);
    await send(tester, const SelfCheckedIn(10, 0));

    expect(last().selfHopTick, 1);
    expect(last().confettiTick, 1);
    expect(find.text(en.room_checkin_gained(10)), findsOneWidget);
    await drain(tester);
    expect(find.text(en.room_checkin_bonus(20)), findsNothing);
  });

  testWidgets('bonus toast follows', (tester) async {
    await pump(tester);
    await send(tester, const SelfCheckedIn(10, 20));

    expect(find.text(en.room_checkin_gained(10)), findsOneWidget);
    expect(find.text(en.room_checkin_bonus(20)), findsNothing);
    var sawBonus = false;
    for (var i = 0; i < 40 && !sawBonus; i++) {
      await tester.pump(const Duration(milliseconds: 500));
      sawBonus = find.text(en.room_checkin_bonus(20)).evaluate().isNotEmpty;
    }
    expect(sawBonus, isTrue);
  });

  testWidgets('other check-in', (tester) async {
    await pump(tester);
    await send(tester, const OtherCheckedIn('u2', 0));
    expect(last().confettiTick, 0);
    expect(last().selfHopTick, 0);
    expect(find.byType(SnackBar), findsNothing);

    await send(tester, const OtherCheckedIn('u2', 20));
    expect(find.text(en.room_checkin_bonus(20)), findsOneWidget);
    expect(last().confettiTick, 0);
  });

  testWidgets('unlock card shows, then lands', (tester) async {
    await pump(tester);
    await send(tester, const DecorUnlocked('string_lights'));

    expect(card(), findsOneWidget);
    expect(dim(), findsOneWidget);
    expect(find.text(en.decor_unlocked_card), findsOneWidget);
    expect(find.text(en.decor_name_string_lights), findsOneWidget);
    expect(last().hiddenDecor, {'string_lights'});

    await drain(tester);
    expect(card(), findsNothing);
    expect(last().hiddenDecor, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('self check-in plays before the card', (tester) async {
    await pump(tester);
    events
      ..add(const SelfCheckedIn(10, 0))
      ..add(const DecorUnlocked('string_lights'));
    await tester.pump();
    await tester.pump();

    expect(last().confettiTick, 1);
    expect(card(), findsNothing);
    expect(last().hiddenDecor, {'string_lights'});
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pump();
    expect(card(), findsOneWidget);
    await drain(tester);
  });

  testWidgets('at most three cards', (tester) async {
    await pump(tester);
    const ids = [
      'string_lights',
      'potted_tree',
      'wall_map',
      'woven_basket',
      'bookshelf',
    ];
    for (final id in ids) {
      events.add(DecorUnlocked(id));
    }
    await tester.pump();
    await tester.pump();

    expect(last().hiddenDecor, {'string_lights', 'potted_tree', 'wall_map'});
    final cards = <String>{};
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 250));
      for (final id in ids) {
        if (find.byKey(Key('unlock-card-$id')).evaluate().isNotEmpty) {
          cards.add(id);
        }
      }
      expect(
        last().hiddenDecor.intersection({'woven_basket', 'bookshelf'}),
        isEmpty,
      );
    }
    expect(cards, {'string_lights', 'potted_tree', 'wall_map'});
    expect(last().hiddenDecor, isEmpty);
  });

  testWidgets('tap skips the wait', (tester) async {
    await pump(tester);
    await send(tester, const DecorUnlocked('string_lights'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(card(), findsOneWidget);

    await tester.tap(dim(), warnIfMissed: false);
    // The fly-in takes 500 ms; well short of the 2 s hold.
    for (var i = 0; i < 7; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(card(), findsNothing);
    expect(last().hiddenDecor, isEmpty);
  });

  testWidgets('not visible means no card', (tester) async {
    final setVisible = await pump(tester, visible: false);
    await send(tester, const DecorUnlocked('string_lights'));
    expect(card(), findsNothing);
    expect(last().hiddenDecor, isEmpty);

    setVisible(true);
    await tester.pump();
    await drain(tester);
    expect(card(), findsNothing);
  });

  testWidgets('leaving drops the queued cards', (tester) async {
    final setVisible = await pump(tester);
    events
      ..add(const DecorUnlocked('string_lights'))
      ..add(const DecorUnlocked('potted_tree'));
    await tester.pump();
    await tester.pump();
    expect(card(), findsOneWidget);

    setVisible(false);
    await tester.pump();
    expect(card(), findsNothing);
    expect(last().hiddenDecor, isEmpty);

    setVisible(true);
    await tester.pump();
    await drain(tester);
    expect(find.byKey(const Key('unlock-card-potted_tree')), findsNothing);
  });

  testWidgets('reduced motion', (tester) async {
    await pump(tester, calm: true);
    await send(tester, const SelfCheckedIn(10, 0));
    expect(last().selfHopTick, 0);
    expect(last().confettiTick, 0);
    expect(find.text(en.room_checkin_gained(10)), findsOneWidget);
    await drain(tester);

    await send(tester, const DecorUnlocked('string_lights'));
    expect(card(), findsNothing);
    expect(last().hiddenDecor, isEmpty);
    expect(
      find.text(en.decor_unlocked_toast(en.decor_name_string_lights)),
      findsOneWidget,
    );
  });

  testWidgets('card in flight survives a rebuild', (tester) async {
    await pump(tester);
    await send(tester, const DecorUnlocked('string_lights'));
    expect(card(), findsOneWidget);
    // A new snapshot rebuilds the scene; the card carries on.
    views.clear();
    await tester.pump(const Duration(milliseconds: 100));
    await drain(tester);
    expect(card(), findsNothing);
    expect(last().hiddenDecor, isEmpty);
  });
}
