import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/monitoring/crash_report_interceptor.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/network/interceptors/error_map_interceptor.dart';

import '../../helpers/fake_crash_reporter.dart';
import '../network/fake_adapter.dart';

void main() {
  late FakeCrashReporter reporter;

  Future<void> call(Future<ResponseBody> Function() respond) async {
    reporter = FakeCrashReporter();
    final dio = Dio(BaseOptions(baseUrl: 'http://api.test'))
      ..httpClientAdapter = FakeAdapter((_) => respond())
      ..interceptors.addAll([
        ErrorMapInterceptor(),
        CrashReportInterceptor(reporter),
      ]);
    try {
      await dio.get<Object?>('/api/v1/me');
    } on DioException {
      // expected
    }
  }

  ResponseBody err(int status, String code) => ResponseBody.fromString(
    jsonEncode({
      'error': {'code': code, 'message': 'x', 'request_id': 'req-$status'},
    }),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  test('a 500 is reported once with its request id', () async {
    await call(() async => err(500, 'INTERNAL'));

    expect(reporter.failures, hasLength(1));
    expect(reporter.failures.single.requestId, 'req-500');
    expect(reporter.failures.single.status, 500);
  });

  test('an unreadable failure is reported', () async {
    await call(() async => ResponseBody.fromString('<html>', 418));

    expect(reporter.failures.single.code, AppFailure.unknown);
  });

  test('a network failure is not reported', () async {
    await call(
      () async => throw DioException.connectionError(
        requestOptions: RequestOptions(),
        reason: 'offline',
      ),
    );

    expect(reporter.failures, isEmpty);
  });

  for (final (status, code) in [
    (400, 'CODE_INVALID'),
    (403, 'ONBOARDING_REQUIRED'),
    (426, 'UPGRADE_REQUIRED'),
    (429, 'RATE_LIMITED'),
  ]) {
    test('$status $code is not reported', () async {
      await call(() async => err(status, code));

      expect(reporter.failures, isEmpty);
    });
  }
}
