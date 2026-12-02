import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/network/interceptors/account_state_interceptor.dart';
import 'package:petbridge/core/network/interceptors/error_map_interceptor.dart';
import 'package:petbridge/core/network/token_refresher.dart';
import 'package:petbridge/core/storage/secure_store.dart';

import 'auth_interceptor_test.dart' show FakeSecureStore;
import 'fake_adapter.dart';

void main() {
  late List<SessionEnd> reasons;
  late FakeSecureStore store;

  Dio build(int status, String code) {
    final refresher = TokenRefresher(
      store: store,
      refresh: (_) async => const TokenPair(access: 'a', refresh: 'r'),
      onSessionExpired: reasons.add,
    );
    return Dio(BaseOptions(baseUrl: 'http://x'))
      ..httpClientAdapter = FakeAdapter(
        (_) async => jsonBody(status, {
          'error': {'code': code, 'message': 'm', 'request_id': 'r'},
        }),
      )
      ..interceptors.addAll([
        ErrorMapInterceptor(),
        AccountStateInterceptor(refresher: refresher),
      ]);
  }

  setUp(() {
    reasons = [];
    store = FakeSecureStore(const TokenPair(access: 'a', refresh: 'r'));
  });

  test(
    '403 ACCOUNT_PENDING_DELETION ends the session and still fails',
    () async {
      final dio = build(403, 'ACCOUNT_PENDING_DELETION');

      await expectLater(
        dio.get<Object?>('/rooms/mine'),
        throwsA(
          isA<DioException>().having(
            (e) => (e.error! as AppFailure).code,
            'code',
            'ACCOUNT_PENDING_DELETION',
          ),
        ),
      );
      await pumpEventQueue();

      expect(reasons, [SessionEnd.pendingDeletion]);
      expect(store.tokens, isNull);
    },
  );

  test('other 403s do not end the session', () async {
    final dio = build(403, 'NOT_ROOM_OWNER');

    await expectLater(dio.get<Object?>('/x'), throwsA(isA<DioException>()));
    await pumpEventQueue();

    expect(reasons, isEmpty);
    expect(store.tokens, isNotNull);
  });
}
