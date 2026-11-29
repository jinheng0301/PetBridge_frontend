import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';

/// Moves to the room listed after [current] (the user is in at most two).
/// The room and chat tabs share the selection.
void switchToNextRoom(WidgetRef ref, List<Room> rooms, Room current) {
  final i = rooms.indexWhere((r) => r.id == current.id);
  final next = rooms[(i + 1) % rooms.length];
  ref.read(selectedRoomIdProvider.notifier).select(next.id);
}
