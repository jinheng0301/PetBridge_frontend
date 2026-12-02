import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/features/invite/application/share_card.dart';

void main() {
  test('only me: four empty spots', () {
    final s = posterSlots(
      ownPet: 'happy_shiba',
      memberPets: ['happy_shiba'],
      capacity: 5,
    );
    expect(s.others, isEmpty);
    expect(s.empty, 4);
  });

  test('only one copy of my pet type is me', () {
    final s = posterSlots(
      ownPet: 'happy_shiba',
      memberPets: ['happy_shiba', 'lone_leopard', 'happy_shiba'],
      capacity: 5,
    );
    expect(s.others, ['lone_leopard', 'happy_shiba']);
    expect(s.empty, 2);
  });

  test('an unknown pet type keeps its spot, drawn empty', () {
    final s = posterSlots(
      ownPet: 'happy_shiba',
      memberPets: ['happy_shiba', 'dragon'],
      capacity: 5,
    );
    expect(s.others, [null]);
    expect(s.empty, 3);
  });

  test('more members than spots are cut', () {
    final s = posterSlots(
      ownPet: 'happy_shiba',
      memberPets: [
        'happy_shiba',
        'lone_leopard',
        'lone_leopard',
        'lone_leopard',
        'lone_leopard',
        'lone_leopard',
      ],
      capacity: 3,
    );
    expect(s.others, hasLength(2));
    expect(s.empty, 0);
  });

  test('without my pet nothing is taken out', () {
    final s = posterSlots(
      ownPet: null,
      memberPets: ['lone_leopard'],
      capacity: 5,
    );
    expect(s.others, ['lone_leopard']);
    expect(s.empty, 3);
  });
}
