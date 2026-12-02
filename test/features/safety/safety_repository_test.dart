import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/network/interceptors/error_map_interceptor.dart';
import 'package:petbridge/features/safety/application/report_reason.dart';
import 'package:petbridge/features/safety/data/safety_repository.dart';
import 'package:petbridge/gen/pet_bridge_api.dart';

import '../../core/network/fake_adapter.dart';

void main() {
  SafetyRepository repo(FakeAdapter adapter) => ApiSafetyRepository(
    PetBridgeApi(
      Dio(BaseOptions(baseUrl: 'http://x'))
        ..httpClientAdapter = adapter
        ..interceptors.add(ErrorMapInterceptor()),
    ),
  );

  Map<String, Object?> body(RequestOptions o) =>
      (o.data is String ? jsonDecode(o.data as String) : o.data)
          as Map<String, Object?>;

  test('report sends the wire reason and the message id', () async {
    final adapter = FakeAdapter(
      (_) async => jsonBody(201, {
        'data': {'id': 'r1', 'created_at': '2026-12-02T08:00:00Z'},
      }),
    );

    await repo(adapter).report(
      targetUserId: 'u2',
      roomId: 'room',
      messageId: 'm1',
      reason: ReportReason.selfHarm,
      note: '  x  ',
    );

    expect(adapter.seen.single.uri.path, '/api/v1/reports');
    expect(body(adapter.seen.single), {
      'target_user_id': 'u2',
      'room_id': 'room',
      'message_id': 'm1',
      'reason': 'self_harm',
      'note': 'x',
    });
  });

  test('a blank note is left out', () async {
    final adapter = FakeAdapter(
      (_) async => jsonBody(201, {
        'data': {'id': 'r1', 'created_at': '2026-12-02T08:00:00Z'},
      }),
    );

    await repo(adapter).report(
      targetUserId: 'u2',
      roomId: 'room',
      reason: ReportReason.spam,
      note: '   ',
    );

    expect(body(adapter.seen.single).containsKey('note'), isFalse);
    expect(body(adapter.seen.single).containsKey('message_id'), isFalse);
  });

  test('listBlocks keeps the server order', () async {
    final adapter = FakeAdapter(
      (_) async => jsonBody(200, {
        'data': {
          'items': [
            {
              'user_id': 'b',
              'nickname': 'Bo',
              'pet_type': 'happy_shiba',
              'blocked_at': '2026-12-02T08:00:00Z',
            },
            {
              'user_id': 'a',
              'nickname': null,
              'pet_type': null,
              'blocked_at': '2026-12-01T08:00:00Z',
            },
          ],
        },
      }),
    );

    final list = await repo(adapter).listBlocks();

    expect(list.map((b) => b.userId), ['b', 'a']);
    expect(list.last.nickname, isNull);
    expect(list.first.blockedAt, DateTime.utc(2026, 12, 2, 8));
  });

  test('block and unblock hit the right paths', () async {
    final adapter = FakeAdapter((_) async => ResponseBody.fromString('', 204));

    await repo(adapter).block('u2');
    await repo(adapter).unblock('u2');

    expect(adapter.seen[0].method, 'POST');
    expect(body(adapter.seen[0]), {'user_id': 'u2'});
    expect(adapter.seen[1].method, 'DELETE');
    expect(adapter.seen[1].uri.path, '/api/v1/blocks/u2');
  });

  test('BLOCK_LIMIT becomes an AppFailure', () async {
    final adapter = FakeAdapter(
      (_) async => jsonBody(409, {
        'error': {'code': 'BLOCK_LIMIT', 'message': 'm', 'request_id': 'r'},
      }),
    );

    await expectLater(
      repo(adapter).block('u2'),
      throwsA(isA<AppFailure>().having((f) => f.code, 'code', 'BLOCK_LIMIT')),
    );
  });
}
