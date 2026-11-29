import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/storage/prefs_store.dart';
import 'package:petbridge/core/storage/secure_store.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/auth/data/auth_repository.dart';
import 'package:petbridge/features/auth/data/google_auth.dart';

import '../../helpers/fakes.dart';

const _tokens = TokenPair(access: 'a1', refresh: 'r1');

void main() {
  late MockAuthRepository repo;
  late MockGoogleAuth google;
  late MemorySecureStore store;
  late MockPrefsStore prefs;
  late List<String> loggedOut;
  Future<void> Function()? onLogout;

  setUp(() {
    loggedOut = [];
    onLogout = null;
    repo = MockAuthRepository();
    google = MockGoogleAuth();
    store = MemorySecureStore();
    prefs = stubPrefs();
  });

  ProviderContainer makeContainer() => ProviderContainer.test(
    overrides: [
      authRepositoryProvider.overrideWithValue(repo),
      googleAuthProvider.overrideWithValue(google),
      secureStoreProvider.overrideWithValue(store),
      prefsStoreProvider.overrideWithValue(prefs),
      onLogoutProvider.overrideWithValue((userId) async {
        loggedOut.add(userId);
        await onLogout?.call();
      }),
    ],
  );

  /// Reads the controller and waits for its startup restore to finish.
  Future<ProviderContainer> started() async {
    final c = makeContainer()..listen(sessionControllerProvider, (_, _) {});
    await c.read(sessionControllerProvider.notifier).restored;
    return c;
  }

  test('no token -> Unauthenticated', () async {
    final c = await started();
    expect(c.read(sessionControllerProvider), isA<SessionUnauthenticated>());
    verifyNever(repo.me);
  });

  test('token + onboarded=false -> NeedsOnboarding', () async {
    store.tokens = _tokens;
    when(repo.me).thenAnswer((_) async => const Me(id: 'u1', onboarded: false));
    final c = await started();
    expect(c.read(sessionControllerProvider), isA<SessionNeedsOnboarding>());
  });

  test('token + onboarded=true -> Ready', () async {
    store.tokens = _tokens;
    when(repo.me).thenAnswer((_) async => const Me(id: 'u1', onboarded: true));
    final c = await started();
    final s = c.read(sessionControllerProvider);
    expect(s, isA<SessionReady>());
    expect((s as SessionReady).me.id, 'u1');
  });

  test('me() 401 after failed refresh -> Unauthenticated', () async {
    store.tokens = _tokens;
    when(repo.me).thenThrow(const AppFailure('UNAUTHORIZED', status: 401));
    final c = await started();
    expect(c.read(sessionControllerProvider), isA<SessionUnauthenticated>());
    expect(store.tokens, isNull);
  });

  test('network failure at startup stays unknown with the failure', () async {
    store.tokens = _tokens;
    when(repo.me).thenThrow(const AppFailure(AppFailure.network));
    final c = await started();
    final s = c.read(sessionControllerProvider);
    expect(s, isA<SessionUnknown>());
    expect((s as SessionUnknown).failure?.code, AppFailure.network);
    expect(store.tokens, isNotNull);
  });

  test('google cancel stays on login without error', () async {
    when(google.signIn).thenAnswer((_) async => null);
    final c = await started();

    await c.read(sessionControllerProvider.notifier).loginGoogle();

    expect(c.read(sessionControllerProvider), isA<SessionUnauthenticated>());
    verifyNever(() => repo.loginGoogle(any()));
  });

  test('google login with a token loads me', () async {
    when(google.signIn).thenAnswer((_) async => 'id-token');
    when(() => repo.loginGoogle('id-token')).thenAnswer((_) async {});
    when(repo.me).thenAnswer((_) async => const Me(id: 'u1', onboarded: false));
    final c = await started();

    await c.read(sessionControllerProvider.notifier).loginGoogle();

    expect(c.read(sessionControllerProvider), isA<SessionNeedsOnboarding>());
  });

  test('dev login failure propagates and stays unauthenticated', () async {
    when(() => repo.loginDev(any()))
        .thenThrow(const AppFailure('PROVIDER_NOT_CONFIGURED', status: 501));
    final c = await started();

    await expectLater(
      c.read(sessionControllerProvider.notifier).loginDev('dev-a@local'),
      throwsA(isA<AppFailure>()),
    );
    expect(c.read(sessionControllerProvider), isA<SessionUnauthenticated>());
  });

  test('apple login unavailable when disabled', () async {
    final c = await started();
    await expectLater(
      c.read(sessionControllerProvider.notifier).loginApple(),
      throwsA(
        isA<AppFailure>().having(
          (f) => f.code,
          'code',
          'APPLE_LOGIN_UNAVAILABLE',
        ),
      ),
    );
  });

  test('logout clears store and signs out of Google', () async {
    store.tokens = _tokens;
    when(repo.me).thenAnswer((_) async => const Me(id: 'u1', onboarded: true));
    when(repo.logout).thenAnswer((_) async => store.tokens = null);
    when(google.signOut).thenAnswer((_) async {});
    final c = await started();

    await c.read(sessionControllerProvider.notifier).logout();

    expect(c.read(sessionControllerProvider), isA<SessionUnauthenticated>());
    verify(repo.logout).called(1);
    verify(google.signOut).called(1);
    verify(prefs.clear).called(1);
  });

  test('logout still finishes when Google sign-out fails', () async {
    when(repo.logout).thenAnswer((_) async {});
    when(google.signOut).thenThrow(Exception('boom'));
    final c = await started();

    await c.read(sessionControllerProvider.notifier).logout();

    expect(c.read(sessionControllerProvider), isA<SessionUnauthenticated>());
  });

  test('expire moves to Unauthenticated', () async {
    store.tokens = _tokens;
    when(repo.me).thenAnswer((_) async => const Me(id: 'u1', onboarded: true));
    final c = await started();

    c.read(sessionControllerProvider.notifier).expire();

    expect(c.read(sessionControllerProvider), isA<SessionUnauthenticated>());
  });

  group('logout hook', () {
    Future<ProviderContainer> signedIn({bool onboarded = true}) {
      store.tokens = _tokens;
      when(repo.me).thenAnswer((_) async => Me(id: 'u1', onboarded: onboarded));
      when(repo.logout).thenAnswer((_) async => store.tokens = null);
      when(google.signOut).thenAnswer((_) async {});
      return started();
    }

    test('logout runs the hook after the session ends', () async {
      final c = await signedIn();
      Session? during;
      onLogout = () async => during = c.read(sessionControllerProvider);

      await c.read(sessionControllerProvider.notifier).logout();

      expect(loggedOut, ['u1']);
      expect(during, isA<SessionUnauthenticated>());
    });

    test('logout during onboarding runs the hook', () async {
      final c = await signedIn(onboarded: false);
      await c.read(sessionControllerProvider.notifier).logout();
      expect(loggedOut, ['u1']);
    });

    test('logout without a user does not run the hook', () async {
      when(repo.logout).thenAnswer((_) async {});
      when(google.signOut).thenAnswer((_) async {});
      final c = await started();
      await c.read(sessionControllerProvider.notifier).logout();
      expect(loggedOut, isEmpty);
    });

    test('a failing hook does not break logout', () async {
      final c = await signedIn();
      onLogout = () => throw Exception('disk');

      await c.read(sessionControllerProvider.notifier).logout();

      expect(loggedOut, ['u1']);
      expect(c.read(sessionControllerProvider), isA<SessionUnauthenticated>());
    });

    test('a session expiring during logout still runs the hook', () async {
      final c = await signedIn();
      final controller = c.read(sessionControllerProvider.notifier);
      when(repo.logout).thenAnswer((_) async => controller.expire());

      await controller.logout();

      expect(loggedOut, ['u1']);
    });

    test('expire does not run the hook', () async {
      final c = await signedIn();
      c.read(sessionControllerProvider.notifier).expire();
      await pumpEventQueue();
      expect(loggedOut, isEmpty);
    });
  });
}
