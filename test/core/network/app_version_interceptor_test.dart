import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/network/interceptors/app_version_interceptor.dart';
import 'package:petbridge/core/network/interceptors/error_map_interceptor.dart';

import 'fake_adapter.dart';

ResponseBody _json(int status, Object body) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

void main() {
  late int upgrades;
  late List<RequestOptions> seen;

  Dio dio(int status, [Object body = const {'data': null}]) {
    upgrades = 0;
    seen = [];
    return Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = FakeAdapter((o) async {
        seen.add(o);
        return _json(status, body);
      })
      ..interceptors.addAll([
        AppVersionInterceptor('1.4.2', () => upgrades++),
        ErrorMapInterceptor(),
      ]);
  }

  test('adds X-App-Version to every request', () async {
    await dio(200).get<Object?>('/api/v1/me');

    expect(seen.single.headers['X-App-Version'], '1.4.2');
    expect(upgrades, 0);
  });

  test('calls onUpgradeRequired on 426', () async {
    final d = dio(426, {
      'error': {'code': 'UPGRADE_REQUIRED', 'message': 'x', 'request_id': 'r'},
    });

    final f = await d
        .get<Object?>('/api/v1/auth/login/dev')
        .then<AppFailure?>((_) => null, onError: AppFailure.from);

    expect(upgrades, 1);
    expect(f?.code, AppFailure.upgradeRequired);
  });

  for (final status in [400, 403, 500]) {
    test('does not call it on $status', () async {
      final d = dio(status, {
        'error': {'code': 'X', 'message': 'x', 'request_id': 'r'},
      });

      await d
          .get<Object?>('/api/v1/me')
          .catchError(
            (Object _) => Response<Object?>(requestOptions: RequestOptions()),
          );

      expect(upgrades, 0);
    });
  }
}
