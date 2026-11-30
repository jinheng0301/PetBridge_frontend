import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/app/app.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/room_live.dart';
import 'package:petbridge/features/room/data/room_repository.dart';
import 'package:petbridge/features/room/presentation/decor/decor_layer.dart';
import 'package:petbridge/features/room/presentation/decor/decor_page.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';

const me = Me(id: 'u1', onboarded: true);
final at = DateTime.utc(2026, 11, 30, 8);

DecorCatalog catalog({int energy = 95, int? next = 140, int unlocked = 3}) =>
    DecorCatalog(
      energyTotal: energy,
      nextThreshold: next,
      items: [
        for (final (i, (id, t)) in const [
          ('wall_clock', 10),
          ('picture_frame', 40),
          ('floor_lamp', 80),
          ('string_lights', 140),
          ('potted_tree', 220),
          ('wall_map', 320),
          ('woven_basket', 440),
          ('bookshelf', 580),
          ('mailbox', 740),
          ('yarn_ball', 920),
          ('record_player', 1120),
          ('wind_chime', 1340),
        ].indexed)
          DecorEntry(
            itemId: id,
            threshold: t,
            unlockedAt: i < unlocked ? at : null,
          ),
      ],
    );

void main() {
  late MockRoomRepository repo;
  late GoRouter router;

  setUp(() {
    repo = MockRoomRepository();
    when(repo.listMine).thenAnswer((_) async => const []);
  });

  Future<void> pump(WidgetTester tester) async {
    router = GoRouter(
      initialLocation: Routes.decorPath('own'),
      routes: [
        GoRoute(path: Routes.home, builder: (_, _) => const Text('HOME')),
        GoRoute(
          path: Routes.decor,
          builder: (_, s) => DecorPage(roomId: s.pathParameters['id']!),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionControllerProvider.overrideWith(
            () => FakeSessionController(const SessionReady(me)),
          ),
          roomRepositoryProvider.overrideWithValue(repo),
          wsClientProvider.overrideWithValue(null),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(DecorPage)));

  testWidgets('loading then grid', (tester) async {
    when(() => repo.listDecor('own')).thenAnswer((_) async => catalog());
    await pump(tester);
    expect(find.text(en.decor_title), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    final thumbs = tester
        .widgetList<DecorThumb>(find.byType(DecorThumb))
        .toList();
    expect(thumbs.map((t) => t.itemId).take(4), [
      'wall_clock',
      'picture_frame',
      'floor_lamp',
      'string_lights',
    ]);
    expect(thumbs.first.locked, isFalse);
    expect(thumbs[3].locked, isTrue);
    expect(find.text(en.decor_name_wall_clock), findsOneWidget);
    expect(find.text(en.decor_locked(10)), findsNothing);
    expect(find.text(en.decor_locked(140)), findsOneWidget);
  });

  testWidgets('header', (tester) async {
    when(() => repo.listDecor('own')).thenAnswer((_) async => catalog());
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.textContaining(en.decor_header(95, 140)), findsOneWidget);
  });

  testWidgets('header once all are unlocked', (tester) async {
    when(
      () => repo.listDecor('own'),
    ).thenAnswer((_) async => catalog(energy: 1420, next: null, unlocked: 12));
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.textContaining(en.decor_header_all(1420)), findsOneWidget);
    expect(
      find.textContaining(en.decor_locked(10).split(' ').first),
      findsNothing,
    );
  });

  testWidgets('error and retry', (tester) async {
    var calls = 0;
    when(() => repo.listDecor('own')).thenAnswer((_) async {
      if (calls++ == 0) throw const AppFailure(AppFailure.network);
      return catalog();
    });
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text(en.common_retry), findsOneWidget);

    await tester.tap(find.text(en.common_retry));
    await tester.pumpAndSettle();
    expect(find.byType(DecorThumb), findsWidgets);
  });

  testWidgets('ROOM_NOT_FOUND goes home', (tester) async {
    when(() => repo.listDecor('own'))
        .thenThrow(const AppFailure('ROOM_NOT_FOUND', status: 404));
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('refetches when the room unlocks something', (tester) async {
    when(() => repo.listDecor('own')).thenAnswer((_) async => catalog());
    await pump(tester);
    await tester.pumpAndSettle();
    verify(() => repo.listDecor('own')).called(1);

    RoomLive live(Map<String, DateTime> decor) => RoomLive(
      roomId: 'own',
      lastSeq: 1,
      status: RoomStatus.open,
      memberCount: 0,
      capacity: 5,
      isOwner: true,
      members: const [],
      progress: const RoomProgress(energyTotal: 95, nextThreshold: 140),
      decor: decor,
    );
    final notifier = container(tester).read(roomLiveProvider('own').notifier)
      ..set(live({'wall_clock': at}));
    await tester.pumpAndSettle();
    clearInteractions(repo);

    notifier.set(live({'wall_clock': at, 'picture_frame': at}));
    await tester.pumpAndSettle();
    verify(() => repo.listDecor('own')).called(1);
  });

  testWidgets('decor page golden', (tester) async {
    when(() => repo.listDecor('own')).thenAnswer((_) async => catalog());
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(tester);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(DecorPage),
      matchesGoldenFile('goldens/decor_page.png'),
    );
  });
}
