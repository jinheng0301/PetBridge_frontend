/// Room domain objects. Built from the generated API models in `data/`;
/// the rest of the app only sees these.
library;

enum RoomStatus { open, full, closed }

enum RoomRole { owner, member }

class RoomMember {
  const new({
    required this.userId,
    required this.seatNo,
    required this.role,
    this.nickname,
    this.petType,
    this.leavingAt,
  });

  final String userId;
  final String? nickname;
  final String? petType;
  final int seatNo;
  final RoomRole role;

  /// Set while the member's account waits out its deletion grace period.
  final DateTime? leavingAt;
}

/// The owner among [members], if listed.
RoomMember? ownerOf(List<RoomMember> members) {
  for (final m in members) {
    if (m.role == RoomRole.owner) return m;
  }
  return null;
}

/// A room the user is seated in (`GET /rooms/mine`).
class Room {
  const new({
    required this.id,
    required this.isOwner,
    required this.status,
    required this.memberCount,
    required this.capacity,
    required this.members,
    this.regenRemainingToday,
  });

  final String id;

  /// True for the user's own room.
  final bool isOwner;
  final RoomStatus status;
  final int memberCount;
  final int capacity;

  /// Sorted by seat.
  final List<RoomMember> members;

  /// How many more codes the owner may issue today (daily limit only; the
  /// server still decides on `POST /rooms/{id}/codes`). `null` for rooms
  /// the user does not own.
  final int? regenRemainingToday;

  RoomMember? get owner => ownerOf(members);

  int get freeSeats => capacity - memberCount;
}

/// The result of `POST /rooms/{id}/checkin`.
class CheckinOutcome {
  const new({
    required this.already,
    required this.energyGained,
    required this.bonusGained,
    required this.expiresAt,
    required this.energyTotal,
    required this.nextThreshold,
    required this.unlocked,
  });

  /// Checked in already today: nothing gained, nothing to celebrate.
  final bool already;
  final int energyGained;
  final int bonusGained;

  /// The user's next local midnight.
  final DateTime expiresAt;
  final int energyTotal;
  final int? nextThreshold;

  /// Decorations this check-in unlocked (`item_id`s, possibly unknown).
  final List<String> unlocked;
}

/// `GET /rooms/{id}/decor`: the room's energy and the decorations this app
/// knows, in unlock order.
class DecorCatalog {
  const new({
    required this.energyTotal,
    required this.nextThreshold,
    required this.items,
  });

  final int energyTotal;
  final int? nextThreshold;
  final List<DecorEntry> items;
}

class DecorEntry {
  const new({required this.itemId, required this.threshold, this.unlockedAt});

  final String itemId;
  final int threshold;

  /// `null` while locked.
  final DateTime? unlockedAt;
}
