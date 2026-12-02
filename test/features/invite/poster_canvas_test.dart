import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/features/invite/presentation/widgets/poster_canvas.dart';

import '../../helpers/pump_app.dart';

const poster = PosterCanvas(
  petType: 'happy_shiba',
  code: 'ABCD2345',
  memberCount: 3,
  capacity: 5,
  others: ['lone_leopard', 'thinker_owl'],
  empty: 2,
  link: 'https://petbridge.example.com/j/ABCD2345',
);

const alone = PosterCanvas(
  petType: 'happy_shiba',
  code: 'ABCD2345',
  memberCount: 1,
  capacity: 5,
  others: [],
  empty: 4,
  link: 'https://petbridge.example.com/j/ABCD2345',
);

/// Width and height from a PNG's IHDR chunk.
(int, int) pngSize(Uint8List png) {
  final d = ByteData.sublistView(png);
  return (d.getUint32(16), d.getUint32(20));
}

void main() {
  for (final (name, p) in [('poster_3of5', poster), ('poster_1of5', alone)]) {
    testWidgets('$name golden', (tester) async {
      await pumpLocalized(tester, Center(child: RepaintBoundary(child: p)));

      expect(tester.getSize(find.byType(PosterCanvas)), const Size(360, 480));
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(PosterCanvas),
        matchesGoldenFile('goldens/$name.png'),
      );
    });
  }

  testWidgets('the row has one spot per seat but mine', (tester) async {
    await pumpLocalized(tester, const Center(child: poster));
    expect(find.byKey(const Key('poster-pal')), findsNWidgets(2));
    expect(find.byKey(const Key('poster-empty')), findsNWidgets(2));
    expect(find.text(en.share_pals), findsOneWidget);
    expect(find.text(en.share_room_count_left(3, 5, 2)), findsOneWidget);
  });

  testWidgets('alone: the caption counts the open spots', (tester) async {
    await pumpLocalized(tester, const Center(child: alone));
    expect(find.byKey(const Key('poster-empty')), findsNWidgets(4));
    expect(find.text(en.share_slots_left(4)), findsOneWidget);
  });

  testWidgets('capture produces 1080x1440 png', (tester) async {
    final key = GlobalKey();
    await pumpLocalized(
      tester,
      Center(
        // Shown smaller on screen; the capture is still full size.
        child: SizedBox(
          width: 180,
          height: 240,
          child: FittedBox(
            child: RepaintBoundary(key: key, child: poster),
          ),
        ),
      ),
    );

    final png = await tester.runAsync(() => capturePng(key));

    expect(png!.sublist(1, 4), 'PNG'.codeUnits);
    expect(pngSize(png), (1080, 1440));
  });
}
