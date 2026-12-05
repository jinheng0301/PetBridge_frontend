import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/features/push/data/push_platform.dart';

void main() {
  test('parses_dm_payload', () {
    final tap = PushTap.fromData({
      'type': 'message',
      'room_id': 'r1',
      'peer_id': 'p1',
    });
    expect(tap?.type, 'message');
    expect(tap?.roomId, 'r1');
    expect(tap?.peerId, 'p1');
  });

  test('parses_room_payload_without_peer', () {
    final tap = PushTap.fromData({'type': 'member_joined', 'room_id': 'r1'});
    expect(tap?.type, 'member_joined');
    expect(tap?.roomId, 'r1');
    expect(tap?.peerId, isNull);
  });

  test('missing_type_returns_null', () {
    expect(PushTap.fromData({'room_id': 'r1'}), isNull);
    expect(PushTap.fromData({'type': ''}), isNull);
  });
}
