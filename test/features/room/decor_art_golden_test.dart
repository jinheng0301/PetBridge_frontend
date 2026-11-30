import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/features/room/application/decor_ids.dart';
import 'package:petbridge/features/room/presentation/decor/decor_art.dart';
import 'package:petbridge/features/room/presentation/decor/decor_layer.dart';
import 'package:petbridge/features/room/presentation/room_backdrop.dart';

const _cell = 100.0;

Future<void> _golden(
  WidgetTester tester,
  Size size,
  Widget child,
  String file,
) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: RepaintBoundary(
          key: const ValueKey('golden'),
          child: SizedBox.fromSize(size: size, child: child),
        ),
      ),
    ),
  );
  await expectLater(
    find.byKey(const ValueKey('golden')),
    matchesGoldenFile(file),
  );
}

Widget _sheet({required bool locked}) => ColoredBox(
  color: const Color(0xFFFFF7EE),
  child: Wrap(
    children: [
      for (final id in kDecorIds)
        SizedBox.square(
          dimension: _cell,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: DecorThumb(itemId: id, locked: locked),
          ),
        ),
    ],
  ),
);

void main() {
  test('every known decoration has art and bounds', () {
    expect(decorArt.keys.toSet(), kDecorIds.toSet());
    expect(decorBounds.keys.toSet(), kDecorIds.toSet());
  });

  testWidgets('each decoration alone', (tester) async {
    await _golden(
      tester,
      const Size(_cell * 3, _cell * 4),
      _sheet(locked: false),
      'goldens/decor_items.png',
    );
  });

  testWidgets('locked silhouettes', (tester) async {
    await _golden(
      tester,
      const Size(_cell * 3, _cell * 4),
      _sheet(locked: true),
      'goldens/decor_items_locked.png',
    );
  });

  testWidgets('fully decorated room', (tester) async {
    final all = kDecorIds.toSet();
    await _golden(
      tester,
      const Size(270, 470),
      Stack(
        children: [
          const Positioned.fill(child: RoomBackdrop()),
          Positioned.fill(child: DecorLayer(items: all, foreground: false)),
          Positioned.fill(child: DecorLayer(items: all, foreground: true)),
        ],
      ),
      'goldens/decor_room_all.png',
    );
  });

  testWidgets('a layer draws only its own side', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: DecorLayer(items: {'wall_clock', 'yarn_ball'}, foreground: true),
      ),
    );
    final layer = tester.widget<DecorLayer>(find.byType(DecorLayer));
    expect(layer.visibleItems, {'yarn_ball'});
    expect(find.byType(IgnorePointer), findsWidgets);
  });
}
