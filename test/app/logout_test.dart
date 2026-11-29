import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/app/bootstrap.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/core/storage/prefs_store.dart';
import 'package:petbridge/core/storage/secure_store.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/auth/data/auth_repository.dart';
import 'package:petbridge/features/auth/data/google_auth.dart';
import 'package:petbridge/features/chat/application/chat_sender.dart';
import 'package:petbridge/features/chat/application/chat_sync.dart';
import 'package:petbridge/features/chat/data/chat_database.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';
import 'package:petbridge/features/room/data/room_repository.dart';

import '../features/chat/chat_fixtures.dart';
import '../helpers/fakes.dart';

void main() {
  test('logging out deletes the chat data on disk', () async {
    final support = await Directory.systemTemp.createTemp('petbridge_logout');
    final databases = ChatDatabases(supportDirectory: () async => support);
    final repo = MockAuthRepository();
    final google = MockGoogleAuth();
    final tokens = MemorySecureStore(
      const TokenPair(access: 'a1', refresh: 'r1'),
    );
    when(repo.me)
        .thenAnswer((_) async => const Me(id: 'alice', onboarded: true));
    when(repo.logout).thenAnswer((_) async => tokens.tokens = null);
    when(() => repo.loginDev(any())).thenAnswer((_) async {});
    when(google.signOut).thenAnswer((_) async {});
    final c = ProviderContainer(
      overrides: [
        ...appOverrides,
        authRepositoryProvider.overrideWithValue(repo),
        googleAuthProvider.overrideWithValue(google),
        secureStoreProvider.overrideWithValue(tokens),
        prefsStoreProvider.overrideWithValue(stubPrefs()),
        chatDatabasesProvider.overrideWithValue(databases),
        clockProvider.overrideWithValue(() => at(60)),
      ],
    );
    addTearDown(() async {
      c.dispose();
      await databases.close('alice');
      await support.delete(recursive: true);
    });
    c.listen(chatStoreProvider, (_, _) {});
    final session = c.read(sessionControllerProvider.notifier);
    await session.restored;

    final store = c.read(chatStoreProvider)!;
    final file = File('${support.path}/chat/alice.sqlite');
    await store.upsert([theirs(1)]);
    expect(file.existsSync(), isTrue);

    // Busy while the user logs out.
    final sub = store.watch(kDm).listen((_) {});
    final writes = Future.wait([
      for (var i = 2; i < 50; i++) store.upsert([theirs(i)]),
    ]);
    await session.logout();
    expect(file.existsSync(), isFalse);
    expect(c.read(chatStoreProvider), isNull);
    await writes;
    await sub.cancel();
    await pumpEventQueue();
    expect(file.existsSync(), isFalse);

    // The same user starts over with nothing.
    await session.loginDev('dev-a@local');
    expect(await c.read(chatStoreProvider)!.newestId(kRoom), isNull);
  });

  test('the chat store works again when the same user comes back', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final support = await Directory.systemTemp.createTemp('petbridge_logout');
    final databases = ChatDatabases(supportDirectory: () async => support);
    final repo = MockAuthRepository();
    final google = MockGoogleAuth();
    final rooms = MockRoomRepository();
    final tokens = MemorySecureStore(
      const TokenPair(access: 'a1', refresh: 'r1'),
    );
    when(repo.me)
        .thenAnswer((_) async => const Me(id: 'alice', onboarded: true));
    when(repo.logout).thenAnswer((_) async => tokens.tokens = null);
    when(() => repo.loginDev(any())).thenAnswer((_) async {});
    when(google.signOut).thenAnswer((_) async {});
    when(rooms.listMine).thenAnswer(
      (_) async => const [
        Room(
          id: kRoom,
          isOwner: true,
          status: RoomStatus.open,
          memberCount: 2,
          capacity: 5,
          members: [],
        ),
      ],
    );
    final c = ProviderContainer(
      overrides: [
        ...appOverrides,
        authRepositoryProvider.overrideWithValue(repo),
        googleAuthProvider.overrideWithValue(google),
        secureStoreProvider.overrideWithValue(tokens),
        prefsStoreProvider.overrideWithValue(stubPrefs()),
        roomRepositoryProvider.overrideWithValue(rooms),
        wsClientProvider.overrideWithValue(null),
        chatDatabasesProvider.overrideWithValue(databases),
        clockProvider.overrideWithValue(() => at(60)),
      ],
    );
    addTearDown(() async {
      c.dispose();
      await databases.close('alice');
      await support.delete(recursive: true);
    });
    // All that PetBridgeApp does for chat.
    c
      ..listen(chatSyncProvider, (_, _) {})
      ..listen(chatSenderProvider, (_, _) {});
    final session = c.read(sessionControllerProvider.notifier);
    await session.restored;
    await c.read(roomsProvider.future);
    final before = c.read(chatStoreProvider)!;
    final syncBefore = c.read(chatSyncProvider)!;
    final senderBefore = c.read(chatSenderProvider)!;
    await before.upsert([theirs(1)]);

    // Nobody reads the providers between the two.
    await session.logout();
    await session.loginDev('dev-a@local');

    final store = c.read(chatStoreProvider)!;
    expect(store, isNot(same(before)));
    expect(c.read(chatSyncProvider), isNot(same(syncBefore)));
    expect(c.read(chatSenderProvider), isNot(same(senderBefore)));
    expect(await store.newestId(kRoom), isNull);
    await store.upsert([theirs(2)]);
    expect(await store.newestId(kRoom), idAt(2));
    await c.read(roomsProvider.future);
    await pumpEventQueue();
    expect(await store.newestId(kRoom), idAt(2));
    expect(File('${support.path}/chat/alice.sqlite').existsSync(), isTrue);
  });
}
