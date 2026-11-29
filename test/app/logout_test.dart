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
import 'package:petbridge/features/chat/data/chat_database.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';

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
}
