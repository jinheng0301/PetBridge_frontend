import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';

void main() {
  final t = DateTime.utc(2026, 12, 1, 8);

  test('serverClockProvider adds the offset', () async {
    final offsets = StreamController<Duration>.broadcast();
    final c = ProviderContainer.test(
      overrides: [
        clockProvider.overrideWithValue(() => t),
        serverOffsetSourceProvider.overrideWithValue(offsets.stream),
      ],
    )..listen(serverClockProvider, (_, _) {});

    expect(c.read(serverClockProvider)(), t);

    offsets.add(const Duration(seconds: 30));
    await Future<void>.delayed(Duration.zero);
    expect(c.read(serverClockProvider)(), t.add(const Duration(seconds: 30)));

    offsets.add(const Duration(seconds: -4));
    await Future<void>.delayed(Duration.zero);
    expect(
      c.read(serverClockProvider)(),
      t.subtract(const Duration(seconds: 4)),
    );
    await offsets.close();
  });

  test('no client means no offset', () {
    final c = ProviderContainer.test(
      overrides: [
        clockProvider.overrideWithValue(() => t),
        wsClientProvider.overrideWithValue(null),
      ],
    );
    expect(c.read(serverClockProvider)(), t);
  });
}
