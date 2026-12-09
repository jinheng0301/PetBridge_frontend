import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/core/analytics/analytics.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/room/application/celebration.dart';
import 'package:petbridge/features/room/application/checkin_controller.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';
import 'package:petbridge/features/room/data/room_repository.dart';

import '../../helpers/fake_analytics.dart';
import '../../helpers/fakes.dart';

void main() {
  late FakeAnalytics analytics;
  setUp(() => analytics = FakeAnalytics());
  TestWidgetsFlutterBinding.ensureInitialized();

  const me = Me(id: 'u1', onboarded: true);
  late MockRoomRepository repo;
  late ProviderContainer c;

  final ok = CheckinOutcome(
    already: false,
    energyGained: 10,
    bonusGained: 0,
    expiresAt: DateTime.utc(2026, 12, 1, 16),
    energyTotal: 10,
    nextThreshold: 40,
    unlocked: const ['wall_clock'],
  );

  setUp(() async {
    repo = MockRoomRepository();
    when(repo.listMine).thenAnswer((_) async => const []);
    c = ProviderContainer.test(
      overrides: [
        sessionControllerProvider.overrideWith(
          () => FakeSessionController(const SessionReady(me)),
        ),
        roomRepositoryProvider.overrideWithValue(repo),
        analyticsProvider.overrideWithValue(analytics),
        wsClientProvider.overrideWithValue(null),
      ],
    )..listen(checkinControllerProvider('r1'), (_, _) {});
    await c.read(roomsProvider.future);
    clearInteractions(repo);
  });

  test('a second tap while in flight is ignored', () async {
    final done = Completer<CheckinOutcome>();
    when(() => repo.checkin('r1')).thenAnswer((_) => done.future);
    final n = c.read(checkinControllerProvider('r1').notifier);

    final first = n.checkIn();
    expect(c.read(checkinControllerProvider('r1')), isTrue);
    await n.checkIn();
    done.complete(ok);
    await first;

    verify(() => repo.checkin('r1')).called(1);
    expect(c.read(checkinControllerProvider('r1')), isFalse);
  });

  test('the outcome reaches the coordinator', () async {
    when(() => repo.checkin('r1')).thenAnswer((_) async => ok);
    final got = <Celebration>[];
    c.read(realtimeCoordinatorProvider).celebrations('r1').listen(got.add);

    await c.read(checkinControllerProvider('r1').notifier).checkIn();
    await Future<void>.delayed(Duration.zero);

    expect(got.single, isA<SelfCheckedIn>());
    expect(analytics.events, [const AnalyticsEvent.checkinDone()]);
  });

  test('ROOM_NOT_FOUND refreshes rooms and rethrows', () async {
    when(() => repo.checkin('r1'))
        .thenThrow(const AppFailure('ROOM_NOT_FOUND', status: 404));

    await expectLater(
      c.read(checkinControllerProvider('r1').notifier).checkIn(),
      throwsA(isA<AppFailure>()),
    );
    verify(repo.listMine).called(1);
    expect(c.read(checkinControllerProvider('r1')), isFalse);
  });

  test('RATE_LIMITED rethrows and clears in-flight', () async {
    when(() => repo.checkin('r1'))
        .thenThrow(const AppFailure('RATE_LIMITED', status: 429));

    await expectLater(
      c.read(checkinControllerProvider('r1').notifier).checkIn(),
      throwsA(isA<AppFailure>().having((f) => f.code, 'code', 'RATE_LIMITED')),
    );
    verifyNever(repo.listMine);
    expect(c.read(checkinControllerProvider('r1')), isFalse);
    expect(analytics.events, isEmpty);
  });
}
