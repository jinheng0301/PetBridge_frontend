import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/network/interceptors/device_id_interceptor.dart';

import 'fake_adapter.dart';

void main() {
  late FakeAdapter adapter;
  late Dio dio;

  setUp(() {
    adapter = FakeAdapter((_) async => jsonBody(200, {'ok': true}));
    dio = Dio(BaseOptions(baseUrl: 'http://x'))
      ..httpClientAdapter = adapter
      ..interceptors.add(DeviceIdInterceptor(() async => 'install-1'));
  });

  test('adds_header_to_login_paths', () async {
    for (final p in ['dev', 'google', 'apple']) {
      await dio.post<Object?>('/api/v1/auth/login/$p');
    }
    expect(
      adapter.seen.map((o) => o.headers['X-Device-ID']),
      everyElement('install-1'),
    );
  });

  test('skips_other_paths', () async {
    await dio.get<Object?>('/api/v1/me');
    await dio.post<Object?>('/api/v1/auth/refresh');
    expect(
      adapter.seen.map((o) => o.headers.containsKey('X-Device-ID')),
      everyElement(isFalse),
    );
  });
}
