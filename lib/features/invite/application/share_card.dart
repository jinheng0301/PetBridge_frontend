import 'package:petbridge/features/invite/application/codes.dart';
import 'package:petbridge/features/pet/presentation/pet_catalog.dart';

/// What a share poster shows (`GET /codes/{code}/share-card`): pets only,
/// no names.
class ShareCard {
  const new({
    required this.code,
    required this.status,
    required this.expiresAt,
    required this.memberCount,
    required this.capacity,
    required this.memberPets,
    this.petType,
  });

  final String code;
  final CodeStatus status;
  final DateTime expiresAt;

  /// The user's own pet.
  final String? petType;
  final int memberCount;
  final int capacity;

  /// The pets of everyone seated, the user included.
  final List<String> memberPets;
}

/// The poster's row under the user's pet: the others' pets (`others`, an
/// unknown type as `null`) and how many seats are still `empty`.
typedef PosterSlots = ({List<String?> others, int empty});

/// `memberPets` without one copy of `ownPet` (that one is the user), cut
/// to the `capacity - 1` seats the row has.
PosterSlots posterSlots({
  required String? ownPet,
  required List<String> memberPets,
  required int capacity,
}) {
  final rest = [...memberPets];
  if (ownPet != null) rest.remove(ownPet);
  final seats = capacity - 1 < 0 ? 0 : capacity - 1;
  final others = [
    for (final pet in rest.take(seats))
      if (isKnownPet(pet)) pet else null,
  ];
  return (others: others, empty: seats - others.length);
}
