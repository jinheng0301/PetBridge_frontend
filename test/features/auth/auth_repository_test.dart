import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/network/interceptors/error_map_interceptor.dart';
import 'package:petbridge/core/storage/secure_store.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/data/auth_repository.dart';
import 'package:petbridge/gen/pet_bridge_api.dart';

import '../../core/network/fake_adapter.dart';
import '../../helpers/fakes.dart';

Map<String, Object?> _login(String access, String refresh) => {
  'data': {
    'access_token': access,
    'refresh_token': refresh,
    'expires_in': 900,
    'user': {
      'id': 'u1',
      'onboarded': false,
      'account_state': 'active',
      'delete_after': null,
    },
  },
};

void main() {
  late MemorySecureStore store;

  ApiAuthRepository repo(FakeAdapter adapter) {
    final dio = Dio(BaseOptions(baseUrl: 'http://test'))
      ..httpClientAdapter = adapter
      ..interceptors.add(ErrorMapInterceptor());
    return ApiAuthRepository(PetBridgeApi(dio), store);
  }

  setUp(() => store = MemorySecureStore());

  test('dev login stores the token pair', () async {
    final adapter = FakeAdapter((_) async => jsonBody(200, _login('a', 'r')));

    await repo(adapter).loginDev('dev-a@local');

    expect(store.tokens?.access, 'a');
    expect(store.tokens?.refresh, 'r');
    expect(adapter.seen.single.uri.path, '/api/v1/auth/login/dev');
  });

  test('me maps the profile', () async {
    final adapter = FakeAdapter(
      (_) async => jsonBody(200, {
        'data': {
          'id': 'u1',
          'onboarded': true,
          'account_state': 'active',
          'delete_after': null,
          'nickname': 'Aki',
          'mbti': 'ENFP',
          'pet_type': 'happy_shiba',
          'native_lang': 'zh-Hant',
          'age_band': '13_17',
          'tz': 'Asia/Taipei',
        },
      }),
    );

    final me = await repo(adapter).me();

    expect(me.onboarded, isTrue);
    expect(me.nativeLang, 'zh-Hant');
    expect(me.ageBand, '13_17');
    expect(me.petType, 'happy_shiba');
    expect(me.tz, 'Asia/Taipei');
  });

  test('me maps native_lang_next_change_at', () async {
    final adapter = FakeAdapter(
      (_) async => jsonBody(200, {
        'data': {
          'id': 'u1',
          'onboarded': true,
          'account_state': 'active',
          'delete_after': null,
          'native_lang': 'ko',
          'native_lang_next_change_at': '2027-01-03T06:48:55Z',
        },
      }),
    );

    final me = await repo(adapter).me();

    expect(me.nativeLangNextChangeAt, DateTime.utc(2027, 1, 3, 6, 48, 55));
  });

  test('updateNativeLang sends PATCH /me with only native_lang', () async {
    final adapter = FakeAdapter(
      (_) async => jsonBody(200, {
        'data': {
          'id': 'u1',
          'onboarded': true,
          'account_state': 'active',
          'delete_after': null,
          'native_lang': 'ko',
          'native_lang_next_change_at': '2027-01-03T06:48:55Z',
        },
      }),
    );

    final me = await repo(adapter).updateNativeLang('ko');

    final req = adapter.seen.single;
    expect(req.method, 'PATCH');
    expect(req.uri.path, '/api/v1/me');
    expect(jsonDecode(jsonEncode(req.data)), {'native_lang': 'ko'});
    expect(me.nativeLang, 'ko');
    expect(me.nativeLangNextChangeAt, isNotNull);
  });

  test('updateNativeLang cooldown becomes AppFailure with details', () async {
    final adapter = FakeAdapter(
      (_) async => jsonBody(409, {
        'error': {
          'code': 'NATIVE_LANG_COOLDOWN',
          'message': 'x',
          'details': {'next_change_at': '2027-01-03T06:48:55Z'},
        },
      }),
    );

    await expectLater(
      repo(adapter).updateNativeLang('en'),
      throwsA(
        isA<AppFailure>()
            .having((f) => f.code, 'code', 'NATIVE_LANG_COOLDOWN')
            .having(
              (f) => f.details['next_change_at'],
              'next_change_at',
              '2027-01-03T06:48:55Z',
            ),
      ),
    );
  });

  test('server errors become AppFailure', () async {
    final adapter = FakeAdapter(
      (_) async => jsonBody(403, {
        'error': {'code': 'ACCOUNT_DISABLED', 'message': 'x'},
      }),
    );

    await expectLater(
      repo(adapter).loginDev('x@local'),
      throwsA(
        isA<AppFailure>().having((f) => f.code, 'code', 'ACCOUNT_DISABLED'),
      ),
    );
    expect(store.tokens, isNull);
  });

  test('logout clears tokens even when the server call fails', () async {
    store.tokens = const TokenPair(access: 'a', refresh: 'r');
    final adapter = FakeAdapter((_) async => jsonBody(500, {}));

    await repo(adapter).logout();

    expect(store.tokens, isNull);
    expect(adapter.seen.single.uri.path, '/api/v1/auth/logout');
  });
  test('me maps account_state and delete_after', () async {
    final adapter = FakeAdapter(
      (_) async => jsonBody(200, {
        'data': {
          'id': 'u1',
          'onboarded': true,
          'account_state': 'pending_deletion',
          'delete_after': '2026-12-05T08:00:00Z',
        },
      }),
    );

    final me = await repo(adapter).me();

    expect(me.accountStatus, AccountStatus.pendingDeletion);
    expect(me.deleteAfter, DateTime.utc(2026, 12, 5, 8));
  });

  test('deleteMe returns delete_after', () async {
    final adapter = FakeAdapter(
      (_) async => jsonBody(200, {
        'data': {
          'account_state': 'pending_deletion',
          'delete_after': '2026-12-05T08:00:00Z',
        },
      }),
    );

    expect(await repo(adapter).deleteMe(), DateTime.utc(2026, 12, 5, 8));
    expect(adapter.seen.single.method, 'DELETE');
    expect(adapter.seen.single.uri.path, '/api/v1/me');
  });

  test('restore maps the profile', () async {
    final adapter = FakeAdapter(
      (_) async => jsonBody(200, {
        'data': {
          'id': 'u1',
          'onboarded': true,
          'account_state': 'active',
          'delete_after': null,
        },
      }),
    );

    final me = await repo(adapter).restore();

    expect(me.accountStatus, AccountStatus.active);
    expect(adapter.seen.single.uri.path, '/api/v1/me/restore');
  });
}
