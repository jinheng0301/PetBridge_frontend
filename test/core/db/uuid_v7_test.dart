import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/db/uuid_v7.dart';

void main() {
  final t = DateTime.utc(2026, 11, 25, 9, 10, 11, 123);

  test('floor then time round trips to the millisecond', () {
    final floor = uuidV7Floor(t);
    expect(uuidV7Time(floor), t);
    expect(uuidV7Time(floor).isUtc, isTrue);
    expect(floor, endsWith('-7000-8000-000000000000'));
    expect(floor, hasLength(36));
    // A local time names the same instant.
    expect(uuidV7Floor(t.toLocal()), floor);
  });

  test('reads the time of a real id', () {
    // The example in RFC 9562, appendix A.6.
    expect(
      uuidV7Time('017F22E2-79B0-7CC3-98C4-DC0C0C07398F'),
      DateTime.utc(2022, 2, 22, 19, 22, 22),
    );
  });

  test('floor sorts before any id of that millisecond', () {
    final floor = uuidV7Floor(t);
    final time = floor.substring(0, 14);
    expect(floor.compareTo('${time}7000-8000-000000000001'), lessThan(0));
    expect(floor.compareTo('${time}7fff-bfff-ffffffffffff'), lessThan(0));
    final before = uuidV7Floor(t.subtract(const Duration(milliseconds: 1)));
    expect(
      '${before.substring(0, 14)}7fff-bfff-ffffffffffff'.compareTo(floor),
      lessThan(0),
    );
  });

  test('client ids are 32 hex chars and differ', () {
    final ids = {for (var i = 0; i < 100; i++) newClientMsgId()};
    expect(ids, hasLength(100));
    for (final id in ids) {
      expect(id, matches(RegExp(r'^[0-9a-f]{32}$')));
    }
  });
}
