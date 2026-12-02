import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';
import 'package:petbridge/features/safety/application/blocks.dart';
import 'package:petbridge/features/safety/data/safety_repository.dart';

class MockSafetyRepository extends Mock implements SafetyRepository;

void main() {
  final now = DateTime.utc(2026, 12, 2, 8);
  late MockSafetyRepository repo;
  late List<String> dropped;
  late List<String> restored;
  late String? userId;

  setUp(() {
    repo = MockSafetyRepository();
    dropped = [];
    restored = [];
    userId = 'me';
    when(repo.listBlocks).thenAnswer(
      (_) async => [
        BlockedPerson(userId: 'old', blockedAt: DateTime.utc(2026, 12)),
      ],
    );
  });

  ProviderContainer make() => ProviderContainer.test(
    overrides: [
      safetyRepositoryProvider.overrideWithValue(repo),
      readyUserIdProvider.overrideWith((_) => userId),
      clockProvider.overrideWithValue(() => now),
      blockEffectsProvider.overrideWithValue((
        dropMessages: (id) async => dropped.add(id),
        restoreHistory: (id) async => restored.add(id),
      )),
    ],
  );

  test('loads the server list', () async {
    final c = make();
    final list = await c.read(blocksProvider.future);
    expect(list.map((b) => b.userId), ['old']);
    expect(c.read(isBlockedProvider('old')), isTrue);
    expect(c.read(isBlockedProvider('x')), isFalse);
  });

  test('a failed load counts as nobody blocked', () async {
    when(repo.listBlocks).thenThrow(const AppFailure('NETWORK'));
    final c = make()..listen(blocksProvider, (_, _) {});
    await pumpEventQueue();
    expect(c.read(blocksProvider).hasError, isTrue);
    expect(c.read(isBlockedProvider('old')), isFalse);
  });

  test('without a ready user the list is empty', () async {
    userId = null;
    final c = make();
    expect(await c.read(blocksProvider.future), isEmpty);
    verifyNever(repo.listBlocks);
  });

  test('block adds the person first and drops their messages', () async {
    when(() => repo.block('u1')).thenAnswer((_) async {});
    final c = make();
    await c.read(blocksProvider.future);

    await c
        .read(blocksProvider.notifier)
        .block('u1', nickname: 'Yuki', petType: 'happy_shiba');

    final list = c.read(blocksProvider).value!;
    expect(list.first.userId, 'u1');
    expect(list.first.nickname, 'Yuki');
    expect(list.first.blockedAt, now);
    expect(dropped, ['old', 'u1']);
    expect(c.read(isBlockedProvider('u1')), isTrue);
  });

  test('a failed block changes nothing', () async {
    when(() => repo.block('u1')).thenThrow(const AppFailure('BLOCK_LIMIT'));
    final c = make();
    await c.read(blocksProvider.future);

    await expectLater(
      c.read(blocksProvider.notifier).block('u1'),
      throwsA(isA<AppFailure>()),
    );

    expect(c.read(blocksProvider).value!.map((b) => b.userId), ['old']);
    expect(dropped, ['old']);
  });

  test('unblock removes the person and restores their history', () async {
    when(() => repo.unblock('old')).thenAnswer((_) async {});
    final c = make();
    await c.read(blocksProvider.future);

    await c.read(blocksProvider.notifier).unblock('old');

    expect(c.read(blocksProvider).value, isEmpty);
    expect(restored, ['old']);
  });

  test('a new user loads again', () async {
    final c = make()..listen(blocksProvider, (_, _) {});
    await c.read(blocksProvider.future);
    userId = 'other';
    c.invalidate(readyUserIdProvider);
    await c.read(blocksProvider.future);
    verify(repo.listBlocks).called(2);
  });

  test('a loaded list also clears what blocked people sent here', () async {
    final c = make();
    await c.read(blocksProvider.future);
    expect(dropped, ['old']);
  });

  test('reloadIfFailed reloads only after a failure', () async {
    var fail = true;
    when(repo.listBlocks).thenAnswer((_) async {
      if (fail) throw const AppFailure('NETWORK');
      return [BlockedPerson(userId: 'old', blockedAt: DateTime.utc(2026, 12))];
    });
    final c = make()..listen(blocksProvider, (_, _) {});
    await pumpEventQueue();
    expect(c.read(blocksProvider).hasError, isTrue);

    fail = false;
    c.read(blocksProvider.notifier).reloadIfFailed();
    await c.read(blocksProvider.future);
    expect(c.read(isBlockedProvider('old')), isTrue);

    c.read(blocksProvider.notifier).reloadIfFailed();
    await pumpEventQueue();
    verify(repo.listBlocks).called(2);
  });

  test('blocking while the list failed reloads it from the server', () async {
    var fail = true;
    when(repo.listBlocks).thenAnswer((_) async {
      if (fail) throw const AppFailure('NETWORK');
      return [
        BlockedPerson(userId: 'u1', blockedAt: now),
        BlockedPerson(userId: 'old', blockedAt: DateTime.utc(2026, 12)),
      ];
    });
    when(() => repo.block('u1')).thenAnswer((_) async {});
    final c = make()..listen(blocksProvider, (_, _) {});
    await pumpEventQueue();

    fail = false;
    await c.read(blocksProvider.notifier).block('u1');

    expect(c.read(blocksProvider).value!.map((b) => b.userId), ['u1', 'old']);
    expect(c.read(isBlockedProvider('old')), isTrue);
  });
}
