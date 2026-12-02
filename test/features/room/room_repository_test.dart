import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/network/interceptors/error_map_interceptor.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/data/room_repository.dart';
import 'package:petbridge/gen/pet_bridge_api.dart';

import '../../core/network/fake_adapter.dart';

ApiRoomRepository _repo(FakeAdapter adapter) => ApiRoomRepository(
  PetBridgeApi(
    Dio(BaseOptions(baseUrl: 'http://test'))
      ..httpClientAdapter = adapter
      ..interceptors.add(ErrorMapInterceptor()),
  ),
);

Map<String, Object?> _member(
  String id,
  int seat, {
  String role = 'member',
  String? nickname = 'n',
  String? petType = 'happy_shiba',
}) => {
  'user_id': id,
  'nickname': nickname,
  'pet_type': petType,
  'seat_no': seat,
  'role': role,
};

void main() {
  test('listMine maps rooms and sorts members by seat', () async {
    final adapter = FakeAdapter(
      (_) async => jsonBody(200, {
        'data': [
          {
            'id': 'r1',
            'is_owner': false,
            'status': 'open',
            'member_count': 3,
            'capacity': 5,
            'regen_remaining_today': null,
            'members': [
              _member('u3', 3),
              _member('u1', 1, role: 'owner', nickname: 'Hikari'),
              _member('u2', 2),
            ],
          },
        ],
      }),
    );

    final rooms = await _repo(adapter).listMine();

    expect(adapter.seen.single.uri.path, '/api/v1/rooms/mine');
    final r = rooms.single;
    expect(r.id, 'r1');
    expect(r.isOwner, isFalse);
    expect(r.status, RoomStatus.open);
    expect(r.memberCount, 3);
    expect(r.capacity, 5);
    expect(r.freeSeats, 2);
    expect(r.members.map((m) => m.seatNo), [1, 2, 3]);
    expect(r.owner?.nickname, 'Hikari');
    expect(r.owner?.role, RoomRole.owner);
    expect(r.regenRemainingToday, isNull);
  });

  test('listMine tolerates null nickname and pet_type', () async {
    final adapter = FakeAdapter(
      (_) async => jsonBody(200, {
        'data': [
          {
            'id': 'r1',
            'is_owner': true,
            'status': 'full',
            'member_count': 1,
            'capacity': 1,
            'regen_remaining_today': 0,
            'members': [
              _member('u1', 1, role: 'owner', nickname: null, petType: null),
            ],
          },
        ],
      }),
    );

    final m = (await _repo(adapter).listMine()).single.members.single;

    expect(m.nickname, isNull);
    expect(m.petType, isNull);
  });

  test('listMine maps regen_remaining_today', () async {
    final adapter = FakeAdapter(
      (_) async => jsonBody(200, {
        'data': [
          {
            'id': 'own',
            'is_owner': true,
            'status': 'open',
            'member_count': 1,
            'capacity': 5,
            'regen_remaining_today': 2,
            'members': [_member('u1', 1, role: 'owner')],
          },
          {
            'id': 'other',
            'is_owner': false,
            'status': 'open',
            'member_count': 2,
            'capacity': 5,
            'regen_remaining_today': null,
            'members': [_member('u9', 1, role: 'owner'), _member('u1', 2)],
          },
        ],
      }),
    );

    final rooms = await _repo(adapter).listMine();

    expect(rooms.map((r) => r.regenRemainingToday), [2, null]);
  });

  group('admin actions', () {
    Map<String, Object?> result() => {
      'data': {
        'room': {
          'id': 'r1',
          'status': 'open',
          'member_count': 1,
          'capacity': 5,
        },
      },
    };

    test('removeMember hits DELETE members/{user}', () async {
      final adapter = FakeAdapter((_) async => jsonBody(200, result()));

      await _repo(adapter).removeMember('r1', 'u2');

      expect(adapter.seen.single.method, 'DELETE');
      expect(adapter.seen.single.uri.path, '/api/v1/rooms/r1/members/u2');
    });

    test('dissolve hits POST dissolve', () async {
      final adapter = FakeAdapter((_) async => jsonBody(200, result()));

      await _repo(adapter).dissolve('r1');

      expect(adapter.seen.single.method, 'POST');
      expect(adapter.seen.single.uri.path, '/api/v1/rooms/r1/dissolve');
    });

    test('leave hits POST leave', () async {
      final adapter = FakeAdapter(
        (_) async => ResponseBody.fromString('', 204),
      );

      await _repo(adapter).leave('r1');

      expect(adapter.seen.single.method, 'POST');
      expect(adapter.seen.single.uri.path, '/api/v1/rooms/r1/leave');
    });

    test('errors become AppFailure', () async {
      final adapter = FakeAdapter(
        (_) async => jsonBody(409, {
          'error': {
            'code': 'OWNER_CANNOT_LEAVE',
            'message': 'x',
            'request_id': 'r',
          },
        }),
      );

      await expectLater(
        _repo(adapter).leave('r1'),
        throwsA(
          isA<AppFailure>()
              .having((f) => f.code, 'code', 'OWNER_CANNOT_LEAVE')
              .having((f) => f.status, 'status', 409),
        ),
      );
    });
  });

  test('checkin maps the result', () async {
    final adapter = FakeAdapter(
      (_) async => jsonBody(200, {
        'data': {
          'already': false,
          'energy_gained': 10,
          'bonus_gained': 20,
          'checkin_expires_at': '2026-12-01T16:00:00Z',
          'energy_total': 150,
          'next_threshold': null,
          'unlocked': ['string_lights'],
        },
      }),
    );

    final o = await _repo(adapter).checkin('r1');

    expect(adapter.seen.single.method, 'POST');
    expect(adapter.seen.single.uri.path, '/api/v1/rooms/r1/checkin');
    expect(o.already, isFalse);
    expect(o.energyGained, 10);
    expect(o.bonusGained, 20);
    expect(o.expiresAt, DateTime.utc(2026, 12, 1, 16));
    expect(o.energyTotal, 150);
    expect(o.nextThreshold, isNull);
    expect(o.unlocked, ['string_lights']);
  });

  test('listDecor drops unknown ids and keeps order', () async {
    final adapter = FakeAdapter(
      (_) async => jsonBody(200, {
        'data': {
          'energy_total': 95,
          'next_threshold': 140,
          'items': [
            {
              'item_id': 'wall_clock',
              'threshold': 10,
              'unlocked_at': '2026-11-30T08:00:00Z',
            },
            {'item_id': 'mystery', 'threshold': 20, 'unlocked_at': null},
            {'item_id': 'string_lights', 'threshold': 140, 'unlocked_at': null},
          ],
        },
      }),
    );

    final cat = await _repo(adapter).listDecor('r1');

    expect(adapter.seen.single.uri.path, '/api/v1/rooms/r1/decor');
    expect(cat.energyTotal, 95);
    expect(cat.nextThreshold, 140);
    expect(cat.items.map((e) => e.itemId), ['wall_clock', 'string_lights']);
    expect(cat.items.first.unlockedAt, DateTime.utc(2026, 11, 30, 8));
    expect(cat.items.last.threshold, 140);
    expect(cat.items.last.unlockedAt, isNull);
  });

  test('checkin maps errors to AppFailure', () async {
    final adapter = FakeAdapter(
      (_) async => jsonBody(404, {
        'error': {'code': 'ROOM_NOT_FOUND', 'message': 'x'},
      }),
    );
    await expectLater(
      _repo(adapter).checkin('r1'),
      throwsA(
        isA<AppFailure>().having((f) => f.code, 'code', 'ROOM_NOT_FOUND'),
      ),
    );
  });
  test('listMine maps leaving_at', () async {
    final adapter = FakeAdapter(
      (_) async => jsonBody(200, {
        'data': [
          {
            'id': 'r1',
            'is_owner': true,
            'status': 'open',
            'member_count': 1,
            'capacity': 5,
            'regen_remaining_today': 3,
            'members': [
              {
                ..._member('u1', 1, role: 'owner'),
                'leaving_at': '2026-12-05T08:00:00Z',
              },
            ],
          },
        ],
      }),
    );

    final m = (await _repo(adapter).listMine()).single.members.single;

    expect(m.leavingAt, DateTime.utc(2026, 12, 5, 8));
  });
}
