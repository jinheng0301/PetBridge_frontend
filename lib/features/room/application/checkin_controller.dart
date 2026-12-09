import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show NotifierProviderFamily;
import 'package:petbridge/core/analytics/analytics.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';
import 'package:petbridge/features/room/data/room_repository.dart';

/// Checks the user in to one room. State: a request is in flight.
class CheckinController extends Notifier<bool> {
  new(this.roomId);

  final String roomId;

  @override
  bool build() => false;

  /// `POST /rooms/{id}/checkin`, then hands the result to the coordinator.
  /// A tap while one is in flight does nothing. Throws [AppFailure]; on
  /// `ROOM_NOT_FOUND` the room list is refreshed first.
  Future<void> checkIn() async {
    if (state) return;
    state = true;
    final coordinator = ref.read(realtimeCoordinatorProvider)
      ..beginCheckin(roomId);
    try {
      final outcome = await ref.read(roomRepositoryProvider).checkin(roomId);
      coordinator.applyCheckin(roomId, outcome);
      ref.read(analyticsProvider).log(const AnalyticsEvent.checkinDone());
    } on AppFailure catch (f) {
      if (f.code == 'ROOM_NOT_FOUND' && ref.mounted) {
        try {
          await ref.read(roomsProvider.notifier).refresh();
        } on Object {
          // The room list keeps its own error state.
        }
      }
      rethrow;
    } finally {
      coordinator.endCheckin(roomId);
      if (ref.mounted) state = false;
    }
  }
}

final NotifierProviderFamily<CheckinController, bool, String>
checkinControllerProvider = NotifierProvider.family(CheckinController.new);
