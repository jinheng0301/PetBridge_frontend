import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/core/network/interceptors/error_map_interceptor.dart';
import 'package:petbridge/features/settings/application/export_controller.dart';
import 'package:petbridge/features/settings/data/export_repository.dart';

import '../../core/network/fake_adapter.dart';

void main() {
  late Directory tmp;
  late List<String> shared;
  late List<bool> existedWhenShared;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('export_test');
    shared = [];
    existedWhenShared = [];
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  ProviderContainer make(
    Future<ResponseBody> Function(RequestOptions o) handler,
  ) {
    final adapter = FakeAdapter(handler);
    final dio = Dio(BaseOptions(baseUrl: 'http://x'))
      ..httpClientAdapter = adapter
      ..interceptors.add(ErrorMapInterceptor());
    final c = ProviderContainer(
      overrides: [
        exportRepositoryProvider.overrideWithValue(
          ApiExportRepository(dio, tempDir: () async => tmp),
        ),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 6, 10)),
        exportSinkProvider.overrideWithValue((file) async {
          shared.add(file.path.split(Platform.pathSeparator).last);
          existedWhenShared.add(file.existsSync());
        }),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  ResponseBody ok(String body, {String? disposition}) =>
      ResponseBody.fromString(
        body,
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
          'content-disposition': ?(disposition == null ? null : [disposition]),
        },
      );

  Future<ExportResult> run(ProviderContainer c) =>
      c.read(exportControllerProvider.notifier).run();

  test('success_writes_file_and_shares', () async {
    final c = make((o) async {
      expect(o.path, '/api/v1/me/export');
      expect(o.receiveTimeout, const Duration(seconds: 70));
      return ok('{"profile":{"id":"u1"},"letters":[]}');
    });
    expect(await run(c), ExportResult.done);
    expect(shared, ['petbridge-export-2026-12-06.json']);
    expect(existedWhenShared, [isTrue]);
    expect(tmp.listSync(), isEmpty, reason: 'deleted after sharing');
    expect(c.read(exportControllerProvider), isFalse);
  });

  test('uses_content_disposition_name', () async {
    final c = make(
      (_) async => ok(
        '{}',
        disposition: 'attachment; filename="petbridge-export-u1.json"',
      ),
    );
    await run(c);
    expect(shared, ['petbridge-export-u1.json']);
  });

  test('a path in content_disposition is not trusted', () async {
    final c = make(
      (_) async => ok('{}', disposition: 'attachment; filename="../../x.json"'),
    );
    await run(c);
    expect(shared, ['x.json']);
  });

  test('truncated_body_ending_in_brace_fails', () async {
    final c = make((_) async => ok('{"letters":[{"a":1}'));
    expect(await run(c), ExportResult.failed);
    expect(shared, isEmpty);
    expect(tmp.listSync(), isEmpty);
  });

  test('non_object_json_fails', () async {
    final c = make((_) async => ok('[1,2]'));
    expect(await run(c), ExportResult.failed);
  });

  test('hourly_429', () async {
    final c = make(
      (_) async => jsonBody(429, {
        'error': {
          'code': 'RATE_LIMITED',
          'message': 'x',
          'details': {'reason': 'export_hourly'},
        },
      }),
    );
    expect(await run(c), ExportResult.hourly);
  });

  test('busy_503', () async {
    final c = make(
      (_) async => jsonBody(503, {
        'error': {'code': 'NOT_READY', 'message': 'x'},
      }),
    );
    expect(await run(c), ExportResult.busy);
  });

  test('other_errors_fail', () async {
    final c = make(
      (_) async => jsonBody(500, {
        'error': {'code': 'INTERNAL', 'message': 'x'},
      }),
    );
    expect(await run(c), ExportResult.failed);
  });

  test('second_tap_while_busy_ignored', () async {
    var calls = 0;
    final c = make((_) async {
      calls++;
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return ok('{}');
    });
    final first = run(c);
    expect(c.read(exportControllerProvider), isTrue);
    expect(await run(c), ExportResult.ignored);
    await first;
    expect(calls, 1);
  });
}
