import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/app.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/pet/presentation/pet_view.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/room_live.dart';
import 'package:petbridge/features/room/application/room_view.dart';
import 'package:petbridge/features/room/presentation/decor/confetti_burst.dart';
import 'package:petbridge/features/room/presentation/decor/decor_layer.dart';
import 'package:petbridge/features/room/presentation/room_scene.dart';

import '../../helpers/pump_app.dart';

const sceneSize = Size(400, 560);

LiveMember live(
  String id,
  int seat, {
  String? nickname,
  String? petType = 'thinker_owl',
  Presence presence = Presence.online,
  DateTime? checkinExpiresAt,
}) => LiveMember(
  userId: id,
  seatNo: seat,
  role: seat == 1 ? RoomRole.owner : RoomRole.member,
  presence: presence,
  nickname: nickname ?? id,
  petType: petType,
  checkinExpiresAt: checkinExpiresAt,
);

RoomView view(
  List<LiveMember> members, {
  bool isOwner = true,
  Map<String, DateTime> decor = const {},
}) => RoomView(
  roomId: 'own',
  isOwner: isOwner,
  memberCount: members.length,
  capacity: 5,
  members: members,
  decor: decor,
);

Finder pet(String userId) => find.byKey(Key('room-pet-$userId'));

void main() {
  late StreamController<PetAction> actions;
  late List<String> tapped;
  late int invites;

  setUp(() {
    actions = StreamController<PetAction>.broadcast();
    tapped = [];
    invites = 0;
  });

  tearDown(() => actions.close());

  Future<void> pump(
    WidgetTester tester,
    RoomView v, {
    bool withInvite = true,
    DateTime? now,
    Set<String> hiddenDecor = const {},
    int selfHopTick = 0,
    int confettiTick = 0,
  }) => pumpLocalized(
    tester,
    Center(
      child: SizedBox.fromSize(
        size: sceneSize,
        child: RoomScene(
          view: v,
          meId: 'u1',
          actions: actions.stream,
          onTapPet: tapped.add,
          onInvite: withInvite ? () => invites++ : null,
          now: now,
          hiddenDecor: hiddenDecor,
          selfHopTick: selfHopTick,
          confettiTick: confettiTick,
        ),
      ),
    ),
  );

  PetView petView(WidgetTester tester, String userId) =>
      tester.widget<PetView>(pet(userId));

  testWidgets('pets sit at their seat anchors', (tester) async {
    await pump(tester, view([live('u1', 1), live('u4', 4)]));

    final origin = tester.getTopLeft(find.byType(RoomScene));
    final box = tester.getRect(pet('u4'));
    expect(box.center.dx - origin.dx, closeTo(sceneSize.width * 0.33, 1));
    expect(box.bottom - origin.dy, closeTo(sceneSize.height * 0.65, 1));
    expect(box.width, closeTo(sceneSize.width * 0.24, 1));

    final owner = tester.getRect(pet('u1'));
    expect(owner.center.dx - origin.dx, closeTo(sceneSize.width * 0.5, 1));
    expect(owner.bottom - origin.dy, closeTo(sceneSize.height * 0.88, 1));
    expect(owner.width, closeTo(sceneSize.width * 0.32, 1));
  });

  testWidgets('offline member sleeps', (tester) async {
    await pump(
      tester,
      view([live('u1', 1), live('u2', 2, presence: Presence.offline)]),
    );

    expect(petView(tester, 'u2').pose, PetPose.sleep);
    expect(petView(tester, 'u1').pose, PetPose.idle);
  });

  testWidgets('unknown presence is idle', (tester) async {
    await pump(tester, view([live('u1', 1, presence: Presence.unknown)]));

    expect(petView(tester, 'u1').pose, PetPose.idle);
  });

  testWidgets('tapping another pet calls tapPet', (tester) async {
    await pump(tester, view([live('u1', 1), live('u2', 2)]));

    await tester.tap(pet('u2'));
    await tester.pump();

    expect(tapped, ['u2']);
  });

  testWidgets('tapping own pet plays locally without tapPet', (tester) async {
    await pump(tester, view([live('u1', 1), live('u2', 2)]));

    await tester.tap(pet('u1'));
    await tester.pump();

    expect(tapped, isEmpty);
    expect(petView(tester, 'u1').cuteTick, 1);
    expect(petView(tester, 'u2').cuteTick, 0);
  });

  testWidgets('incoming action plays cute on target', (tester) async {
    await pump(
      tester,
      view([live('u1', 1), live('u2', 2, presence: Presence.offline)]),
    );

    actions
      ..add(const PetAction(targetUserId: 'u2', fromUserId: 'u1'))
      ..add(const PetAction(targetUserId: 'gone'));
    // Delivered in a microtask: the first pump runs it, the next builds.
    await tester.pumpAndSettle();

    expect(petView(tester, 'u2').cuteTick, 1);
    // Still asleep: cute is a one-shot over the pose.
    expect(petView(tester, 'u2').pose, PetPose.sleep);
    expect(petView(tester, 'u1').cuteTick, 0);
  });

  testWidgets('nameplate shows crown and nickname, falls back to pet name', (
    tester,
  ) async {
    await pump(
      tester,
      view([
        live('u1', 1, nickname: 'Aki'),
        const LiveMember(
          userId: 'u2',
          seatNo: 2,
          role: RoomRole.member,
          presence: Presence.online,
          nickname: '',
          petType: 'thinker_owl',
        ),
      ]),
    );

    final ownerPlate = find.byKey(const Key('room-nameplate-u1'));
    expect(
      find.descendant(of: ownerPlate, matching: find.text('👑')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: ownerPlate, matching: find.text('Aki')),
      findsOneWidget,
    );

    final plate = find.byKey(const Key('room-nameplate-u2'));
    expect(find.descendant(of: plate, matching: find.text('👑')), findsNothing);
    expect(
      find.descendant(of: plate, matching: find.text(en.pet_thinker_owl_name)),
      findsOneWidget,
    );
  });

  testWidgets('long nickname is ellipsized', (tester) async {
    await pump(
      tester,
      view([live('u1', 1), live('u2', 2, nickname: 'H' * 40)]),
    );

    expect(tester.takeException(), isNull);
    final name = find.descendant(
      of: find.byKey(const Key('room-nameplate-u2')),
      matching: find.text('H' * 40),
    );
    expect(tester.widget<Text>(name).overflow, TextOverflow.ellipsis);
    expect(
      tester.getSize(find.byKey(const Key('room-nameplate-u2'))).width,
      lessThanOrEqualTo(tester.getSize(pet('u2')).width * 1.2 + 0.5),
    );
  });

  testWidgets('empty seats are cushions, with invite only when offered', (
    tester,
  ) async {
    await pump(tester, view([live('u1', 1), live('u2', 2)]));

    expect(find.byKey(const Key('room-cushion-3')), findsOneWidget);
    expect(find.byKey(const Key('room-cushion-5')), findsOneWidget);
    expect(find.text(en.room_seat_invite), findsNWidgets(3));

    await tester.tap(find.byKey(const Key('room-seat-invite-4')));
    expect(invites, 1);
  });

  testWidgets('without onInvite empty seats have no invite', (tester) async {
    await pump(tester, view([live('u1', 1)]), withInvite: false);

    expect(find.byKey(const Key('room-cushion-2')), findsOneWidget);
    expect(find.text(en.room_seat_invite), findsNothing);
  });

  testWidgets('a new actions stream replaces the old one', (tester) async {
    final next = StreamController<PetAction>.broadcast();
    addTearDown(next.close);
    final stream = ValueNotifier<Stream<PetAction>>(actions.stream);
    addTearDown(stream.dispose);
    final v = view([live('u1', 1), live('u2', 2)]);

    await pumpLocalized(
      tester,
      Center(
        child: SizedBox.fromSize(
          size: sceneSize,
          child: ValueListenableBuilder(
            valueListenable: stream,
            builder: (_, s, _) => RoomScene(
              view: v,
              meId: 'u1',
              actions: s,
              onTapPet: tapped.add,
            ),
          ),
        ),
      ),
    );

    stream.value = next.stream;
    await tester.pump();
    actions.add(const PetAction(targetUserId: 'u2'));
    next.add(const PetAction(targetUserId: 'u1'));
    await tester.pumpAndSettle();

    expect(petView(tester, 'u2').cuteTick, 0);
    expect(petView(tester, 'u1').cuteTick, 1);
  });

  group('check-in', () {
    final now = DateTime.utc(2026, 12, 1, 8);
    Finder tick(String id) => find.byKey(Key('checkin-tick-$id'));

    testWidgets('checked-in members wear a tick', (tester) async {
      await pump(
        tester,
        view([
          live('u1', 1, checkinExpiresAt: now.add(const Duration(hours: 1))),
          live(
            'u2',
            2,
            presence: Presence.offline,
            checkinExpiresAt: now.add(const Duration(minutes: 1)),
          ),
          live('u3', 3, checkinExpiresAt: now),
          live('u4', 4),
        ]),
        now: now,
      );

      expect(tick('u1'), findsOneWidget);
      expect(tick('u2'), findsOneWidget);
      expect(tick('u3'), findsNothing);
      expect(tick('u4'), findsNothing);
      expect(
        find.bySemanticsLabel(en.room_member_checked_in('u2')),
        findsOneWidget,
      );
      // Over the pet's head, to its right.
      final box = tester.getRect(pet('u1'));
      final t = tester.getRect(tick('u1'));
      expect(t.center.dx, closeTo(box.left + box.width * 0.72, 1));
      expect(t.center.dy, closeTo(box.top + box.width * 0.12, 1));
      expect(t.width, closeTo(box.width * 0.2, 1));
    });

    testWidgets('decorations sit behind and in front of pets', (tester) async {
      final at = DateTime.utc(2026, 11);
      await pump(
        tester,
        view([live('u1', 1)], decor: {'wall_clock': at, 'yarn_ball': at}),
        hiddenDecor: {'wall_clock'},
      );

      final stack = tester.widget<Stack>(
        find
            .descendant(
              of: find.byType(RoomScene),
              matching: find.byType(Stack),
            )
            .first,
      );
      final kinds = [
        for (final c in stack.children)
          switch (c) {
            Positioned(child: final DecorLayer d) =>
              d.foreground ? 'front' : 'back',
            Widget(key: ValueKey<String>(:final value)) =>
              value.split('-').first,
            _ => c.runtimeType.toString(),
          },
      ];
      final back = kinds.indexOf('back');
      final front = kinds.indexOf('front');
      expect(back, greaterThan(-1));
      expect(back, lessThan(kinds.indexOf('pet')));
      expect(front, greaterThan(kinds.indexOf('pet')));
      expect(front, lessThan(kinds.indexOf('plate')));

      final layers = tester.widgetList<DecorLayer>(find.byType(DecorLayer));
      expect(layers.firstWhere((l) => !l.foreground).visibleItems, isEmpty);
      expect(layers.firstWhere((l) => l.foreground).visibleItems, [
        'yarn_ball',
      ]);
    });
  });

  group('celebration', () {
    testWidgets('own hop adds to the cute count', (tester) async {
      await pump(tester, view([live('u1', 1), live('u2', 2)]), selfHopTick: 1);
      expect(petView(tester, 'u1').cuteTick, 1);
      expect(petView(tester, 'u2').cuteTick, 0);
    });

    testWidgets('confetti bursts around the own pet', (tester) async {
      await pump(tester, view([live('u1', 1), live('u2', 2)]));
      expect(find.byType(ConfettiBurst), findsOneWidget);
      expect(tester.widget<ConfettiBurst>(find.byType(ConfettiBurst)).tick, 0);

      await pump(tester, view([live('u1', 1), live('u2', 2)]), confettiTick: 1);
      final burst = tester.widget<ConfettiBurst>(find.byType(ConfettiBurst));
      expect(burst.tick, 1);
      final centre = tester.getCenter(find.byType(ConfettiBurst));
      expect(centre.dx, closeTo(tester.getCenter(pet('u1')).dx, 1));
    });

    testWidgets('a new tick pops in, a first one does not', (tester) async {
      final now = DateTime.utc(2026, 12, 1, 8);
      final later = now.add(const Duration(hours: 1));
      double scaleOf(String id) => tester
          .widget<Transform>(find.byKey(Key('checkin-tick-scale-$id')))
          .transform
          .entry(0, 0);

      await pump(
        tester,
        view([live('u1', 1, checkinExpiresAt: later), live('u2', 2)]),
        now: now,
      );
      expect(scaleOf('u1'), 1);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Center(
              child: SizedBox.fromSize(
                size: sceneSize,
                child: RoomScene(
                  view: view([
                    live('u1', 1, checkinExpiresAt: later),
                    live('u2', 2, checkinExpiresAt: later),
                  ]),
                  meId: 'u1',
                  actions: actions.stream,
                  onTapPet: tapped.add,
                  now: now,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(scaleOf('u2'), lessThan(1));
      await tester.pumpAndSettle();
      expect(scaleOf('u2'), 1);
    });
  });
  testWidgets('a member leaving soon has the tag, even with a long name', (
    tester,
  ) async {
    await pump(
      tester,
      view([
        live('u1', 1),
        LiveMember(
          userId: 'u2',
          seatNo: 2,
          role: RoomRole.member,
          presence: Presence.online,
          nickname: 'H' * 40,
          petType: 'thinker_owl',
          leavingAt: DateTime.utc(2026, 12, 5),
        ),
      ]),
    );

    final plate = find.byKey(const Key('room-nameplate-u2'));
    final tag = find.descendant(
      of: plate,
      matching: find.byKey(const Key('leaving-tag')),
    );
    expect(tag, findsOneWidget);
    final plateRect = tester.getRect(plate);
    final tagRect = tester.getRect(tag);
    expect(plateRect.left <= tagRect.left, isTrue);
    expect(tagRect.right <= plateRect.right + 0.5, isTrue);
    expect(
      find.descendant(
        of: find.byKey(const Key('room-nameplate-u1')),
        matching: find.byKey(const Key('leaving-tag')),
      ),
      findsNothing,
    );
  });
}
