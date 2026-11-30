/// A one-off moment in a room for its scene to play: never derived from a
/// snapshot, so opening the app or reconnecting replays nothing (frontend
/// TRD 11.5).
sealed class Celebration {
  const new();
}

/// The user checked in here from this device (`already` was false).
final class SelfCheckedIn extends Celebration {
  const new(this.energyGained, this.bonusGained);

  final int energyGained;

  /// The everyone-checked-in bonus; 0 when there was none.
  final int bonusGained;
}

/// Another member checked in (`checkin.updated` with their `user_id`).
final class OtherCheckedIn extends Celebration {
  const new(this.userId, this.bonusGained);

  final String userId;
  final int bonusGained;
}

/// A known decoration this device had not seen before was unlocked.
final class DecorUnlocked extends Celebration {
  const new(this.itemId);

  final String itemId;
}
