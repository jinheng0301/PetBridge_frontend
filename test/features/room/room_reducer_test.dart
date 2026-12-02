import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/realtime/ws_frame.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/room_live.dart';
import 'package:petbridge/features/room/application/room_reducer.dart';

Map<String, Object?> _member(
  String id,
  int seat, {
  String role = 'member',
  String presence = 'online',
  String? nickname,
}) => {
  'user_id': id,
  'nickname': nickname ?? id,
  'pet_type': 'cat',
  'seat_no': seat,
  'role': role,
  'presence': presence,
};

WsFrame _snapshot(int seq, {List<Map<String, Object?>>? members}) {
  final list = members ?? [_member('a', 1, role: 'owner')];
  return WsFrame(
    'room.snapshot',
    d: {
      'room_id': 'r1',
      'seq': seq,
      'room': {
        'status': 'open',
        'member_count': list.length,
        'capacity': 4,
        'is_owner': true,
        'members': list,
      },
    },
  );
}

WsFrame _joined(String id, int seat, {int? seq}) =>
    WsFrame('member.joined', seq: seq, d: {'member': _member(id, seat)});

WsFrame _left(String id, {int? seq}) =>
    WsFrame('member.left', seq: seq, d: {'user_id': id});

RoomLive _live({int lastSeq = 5}) =>
    reduceRoom(null, _snapshot(lastSeq)).state!;

void main() {
  test('snapshot replaces state and sets lastSeq', () {
    final old = _live(lastSeq: 50);
    final r = reduceRoom(old, _snapshot(3));
    expect(r.state!.lastSeq, 3);
    expect(r.state!.roomId, old.roomId);
    expect(r.state!.members.single.role, RoomRole.owner);
    expect(r.state!.memberCount, 1);
    expect(r.state!.capacity, 4);
    expect(r.state!.isOwner, isTrue);
    expect(r.state!.status, RoomStatus.open);
    expect(r.state!.buffered, isEmpty);
  });

  test('event with seq <= lastSeq is dropped', () {
    final s = _live();
    final r = reduceRoom(s, _joined('b', 2, seq: 5));
    expect(r.state, same(s));
    expect(r.effects, isEmpty);
  });

  test('next seq applies and advances', () {
    final r = reduceRoom(_live(), _joined('b', 2, seq: 6));
    expect(r.state!.lastSeq, 6);
    expect(r.state!.members.map((m) => m.userId), ['a', 'b']);
  });

  test('gap under 20 buffers and asks for timer', () {
    final s = _live();
    final r1 = reduceRoom(s, _joined('c', 3, seq: 7));
    expect(r1.state!.lastSeq, 5);
    expect(r1.state!.members, hasLength(1));
    expect(r1.state!.buffered.keys, [7]);
    expect(r1.effects.whereType<StartGapTimer>(), hasLength(1));

    final r2 = reduceRoom(r1.state, _joined('b', 2, seq: 6));
    expect(r2.state!.lastSeq, 7);
    expect(r2.state!.members.map((m) => m.userId), ['a', 'b', 'c']);
    expect(r2.state!.buffered, isEmpty);
  });

  test('gap of 20 or more resubscribes', () {
    final r = reduceRoom(_live(), _joined('b', 2, seq: 26));
    expect(r.effects.single, isA<Resubscribe>());
    expect(r.state!.lastSeq, 5);
    expect(r.state!.buffered, isEmpty);
  });

  test('gapTimedOut resubscribes and clears buffer', () {
    final buffered = reduceRoom(_live(), _joined('c', 3, seq: 7)).state!;
    final r = gapTimedOut(buffered);
    expect(r.state!.buffered, isEmpty);
    expect(r.effects.single, isA<Resubscribe>());
    expect((r.effects.single as Resubscribe).roomId, buffered.roomId);
  });

  test('member.joined upserts by user id', () {
    final s = reduceRoom(_live(), _joined('b', 2, seq: 6)).state!;
    final r = reduceRoom(s, _joined('b', 2, seq: 7));
    expect(r.state!.members, hasLength(2));
    expect(r.state!.memberCount, 2);
    expect(r.effects.whereType<MembershipChanged>(), hasLength(1));
  });

  test('member.left removes or ignores', () {
    final s = reduceRoom(_live(), _joined('b', 2, seq: 6)).state!;
    final r = reduceRoom(s, _left('b', seq: 7));
    expect(r.state!.members.map((m) => m.userId), ['a']);
    expect(r.state!.memberCount, 1);
    expect(r.effects.whereType<MembershipChanged>(), hasLength(1));

    final again = reduceRoom(r.state, _left('b', seq: 8));
    expect(again.state!.members, hasLength(1));
    expect(again.state!.memberCount, 1);
    expect(again.state!.lastSeq, 8);
  });

  test('event without seq applies without touching lastSeq', () {
    final s = _live();
    final p = reduceRoom(
      s,
      const WsFrame(
        'presence.update',
        d: {'user_id': 'a', 'status': 'offline'},
      ),
    );
    expect(p.state!.members.single.presence, Presence.offline);
    expect(p.state!.lastSeq, 5);

    final j = reduceRoom(s, _joined('b', 2));
    expect(j.state!.members, hasLength(2));
    expect(j.state!.lastSeq, 5);
    expect(j.effects.single, isA<MembershipChanged>());
  });

  test('events before any snapshot are ignored', () {
    final r = reduceRoom(null, _joined('b', 2, seq: 1));
    expect(r.state, isNull);
    expect(r.effects, isEmpty);
  });

  test('unknown type is ignored', () {
    final s = _live();
    final r = reduceRoom(s, const WsFrame('pet.petted', seq: 6));
    expect(r.state, same(s));
    expect(r.effects, isEmpty);
  });

  group('checkin', () {
    final t1 = DateTime.utc(2026, 12, 1, 16);
    final t2 = DateTime.utc(2026, 12, 2, 16);

    WsFrame snap({
      Map<String, Object?>? progress,
      List<Map<String, Object?>> decor = const [],
      List<Map<String, Object?>>? members,
    }) {
      final f = _snapshot(5, members: members);
      final room = {...f.d['room']! as Map<String, Object?>};
      if (progress != null) room['progress'] = progress;
      room['decor'] = decor;
      return WsFrame('room.snapshot', d: {...f.d, 'room': room});
    }

    WsFrame checkin(String user, DateTime expires, int energy, int? next) =>
        WsFrame(
          'checkin.updated',
          d: {
            'room_id': 'r1',
            'user_id': user,
            'checkin_expires_at': expires.toIso8601String(),
            'energy_total': energy,
            'next_threshold': next,
            'energy_gained': 10,
            'bonus_gained': 0,
          },
        );

    WsFrame unlocked(String item) => WsFrame(
      'decor.unlocked',
      d: {
        'room_id': 'r1',
        'item_id': item,
        'unlocked_at': t1.toIso8601String(),
      },
    );

    Map<String, Object?> decor(String id) => {
      'item_id': id,
      'unlocked_at': t1.toIso8601String(),
    };

    RoomLive live({int energy = 120, int? next = 140}) => reduceRoom(
      null,
      snap(progress: {'energy_total': energy, 'next_threshold': next}),
    ).state!;

    test('snapshot parses progress, decor and checkin_expires_at', () {
      final s = reduceRoom(
        null,
        snap(
          progress: {'energy_total': 95, 'next_threshold': 140},
          decor: [decor('wall_clock'), decor('picture_frame'), decor('x')],
          members: [
            {
              ..._member('a', 1, role: 'owner'),
              'checkin_expires_at': t1.toIso8601String(),
            },
            _member('b', 2),
          ],
        ),
      ).state!;
      expect(s.progress.energyTotal, 95);
      expect(s.progress.nextThreshold, 140);
      expect(s.decor.keys.toSet(), {'wall_clock', 'picture_frame'});
      expect(s.decor['wall_clock'], t1);
      expect(s.members[0].checkinExpiresAt, t1);
      expect(s.members[1].checkinExpiresAt, isNull);
    });

    test('snapshot without progress means zero energy', () {
      final s = reduceRoom(null, snap()).state!;
      expect(s.progress.energyTotal, 0);
      expect(s.progress.nextThreshold, isNull);
      expect(s.decor, isEmpty);
    });

    test('checkin.updated takes the larger energy and the later expiry', () {
      var s = live();
      s = reduceRoom(s, checkin('a', t2, 110, 140)).state!;
      expect(s.progress.energyTotal, 120);
      expect(s.members.single.checkinExpiresAt, t2);
      s = reduceRoom(s, checkin('a', t1, 150, 220)).state!;
      expect(s.progress.energyTotal, 150);
      expect(s.progress.nextThreshold, 220);
      expect(s.members.single.checkinExpiresAt, t2);
    });

    test('checkin.updated carries next_threshold with the larger energy', () {
      var s = live(energy: 1330, next: 1340);
      s = reduceRoom(s, checkin('a', t1, 1350, null)).state!;
      expect(s.progress.energyTotal, 1350);
      expect(s.progress.nextThreshold, isNull);
      s = reduceRoom(s, checkin('a', t1, 1340, 1340)).state!;
      expect(s.progress.nextThreshold, isNull);
    });

    test('decor.unlocked unions and ignores unknown ids', () {
      var s = reduceRoom(null, snap(decor: [decor('wall_clock')])).state!;
      final before = s;
      s = reduceRoom(s, unlocked('wall_clock')).state!;
      s = reduceRoom(s, unlocked('mystery_item')).state!;
      expect(s.decor.keys, ['wall_clock']);
      expect(s.decor, before.decor);
      s = reduceRoom(s, unlocked('floor_lamp')).state!;
      expect(s.decor.keys.toSet(), {'wall_clock', 'floor_lamp'});
    });

    test('events before the snapshot are ignored', () {
      expect(reduceRoom(null, checkin('a', t1, 10, 40)).state, isNull);
      expect(reduceRoom(null, unlocked('wall_clock')).state, isNull);
    });

    test("member.joined keeps a known member's checkin_expires_at", () {
      var s = reduceRoom(
        reduceRoom(null, snap()).state,
        checkin('a', t1, 10, 40),
      ).state!;
      s = reduceRoom(s, _joined('a', 1)).state!;
      s = reduceRoom(s, _joined('b', 2)).state!;
      expect(s.members[0].checkinExpiresAt, t1);
      expect(s.members[1].checkinExpiresAt, isNull);
    });

    test('snapshot replaces progress and decor wholesale', () {
      var s = reduceRoom(
        null,
        snap(
          progress: {'energy_total': 200, 'next_threshold': 220},
          decor: [decor('wall_clock'), decor('picture_frame')],
        ),
      ).state!;
      s = reduceRoom(
        s,
        snap(
          progress: {'energy_total': 100, 'next_threshold': 140},
          decor: [decor('wall_clock')],
        ),
      ).state!;
      expect(s.progress.energyTotal, 100);
      expect(s.decor.keys, ['wall_clock']);
    });

    test('mergeCheckin and mergeDecor are the REST-side merges', () {
      var s = live();
      s = mergeCheckin(
        s,
        userId: 'a',
        expiresAt: t2,
        energyTotal: 130,
        nextThreshold: 140,
      );
      expect(s.progress.energyTotal, 130);
      expect(s.members.single.checkinExpiresAt, t2);
      s = mergeDecor(s, {'string_lights': t1, 'nope': t1});
      expect(s.decor.keys, ['string_lights']);
    });
  });
  group('member.leaving', () {
    final t = DateTime.utc(2026, 12, 5, 8);
    WsFrame leaving(String id, String? at) => WsFrame(
      'member.leaving',
      d: {'room_id': 'r1', 'user_id': id, 'leaving_at': at},
    );

    test('a snapshot member carries leaving_at', () {
      final s = reduceRoom(
        null,
        _snapshot(
          1,
          members: [
            {
              ..._member('a', 1, role: 'owner'),
              'leaving_at': '2026-12-05T08:00:00Z',
            },
          ],
        ),
      ).state!;
      expect(s.members.single.leavingAt, t);
    });

    test('sets and clears leavingAt without effects', () {
      final set = reduceRoom(_live(), leaving('a', '2026-12-05T08:00:00Z'));
      expect(set.state!.members.single.leavingAt, t);
      expect(set.effects, isEmpty);

      final cleared = reduceRoom(set.state, leaving('a', null));
      expect(cleared.state!.members.single.leavingAt, isNull);
    });

    test('an unknown member or no state is ignored', () {
      final s = _live();
      expect(
        reduceRoom(s, leaving('zz', '2026-12-05T08:00:00Z')).state!.members,
        s.members,
      );
      expect(reduceRoom(null, leaving('a', null)).state, isNull);
    });

    test('member.joined carries leaving_at', () {
      final r = reduceRoom(
        _live(),
        WsFrame(
          'member.joined',
          seq: 6,
          d: {
            'member': {
              ..._member('b', 2),
              'leaving_at': '2026-12-05T08:00:00Z',
            },
          },
        ),
      );
      expect(r.state!.members.firstWhere((m) => m.userId == 'b').leavingAt, t);
    });
  });
}
