import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderFamily;
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/features/room/application/room_view.dart';

/// "Now" on the server clock for one room's check-in state. Rebuilds by
/// itself when the earliest future `checkin_expires_at` in the room passes,
/// so ticks vanish and the button comes back without any event.
final ProviderFamily<DateTime, String> checkinNowProvider = Provider.family(
  _checkinNow,
);

DateTime _checkinNow(Ref ref, String roomId) {
  final now = ref.watch(serverClockProvider)();
  final members = ref.watch(roomViewProvider(roomId))?.members ?? const [];
  DateTime? next;
  for (final m in members) {
    final at = m.checkinExpiresAt;
    if (at == null || !at.isAfter(now)) continue;
    if (next == null || at.isBefore(next)) next = at;
  }
  if (next != null) {
    // A millisecond late, so the rebuilt "now" is past the expiry.
    final timer = Timer(
      next.difference(now) + const Duration(milliseconds: 1),
      ref.invalidateSelf,
    );
    ref.onDispose(timer.cancel);
  }
  return now;
}

/// Whether [expiresAt] still marks a check-in at [now].
bool isCheckedIn(DateTime? expiresAt, DateTime now) =>
    expiresAt != null && now.isBefore(expiresAt);
