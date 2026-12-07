// Exports the home screen widget's art (spec 6.8). Runs only on request:
//   $env:EXPORT_WIDGET_ART='1'; flutter test tool/export_widget_art_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/features/pet/presentation/pet_painter.dart';
import 'package:petbridge/features/pet/presentation/pet_spec.dart';
import 'package:petbridge/features/room/presentation/room_backdrop.dart';
import 'package:petbridge/features/widget/domain/widget_art.dart';

const _out = 'android/app/src/main/res/drawable-nodpi';
const _petSize = 192.0;

Future<void> _write(String name, Size size, void Function(Canvas) draw) async {
  final recorder = ui.PictureRecorder();
  draw(Canvas(recorder));
  final image = await recorder.endRecording().toImage(
    size.width.round(),
    size.height.round(),
  );
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File('$_out/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  final run = Platform.environment['EXPORT_WIDGET_ART'] == '1';

  testWidgets('export widget art', (tester) async {
    Directory(_out).createSync(recursive: true);
    await tester.runAsync(() async {
      for (final type in widgetPetTypes) {
        final spec = type == 'default' ? fallbackPetSpec : petSpecs[type]!;
        for (final awake in [true, false]) {
          // No cuteProgress: 0 would draw the cute pose.
          final painter = PetPainter(
            spec: spec,
            pose: awake ? PetPose.idle : PetPose.sleep,
            phase: 0,
          );
          await _write(
            widgetPetImage(type, awake: awake),
            const Size.square(_petSize),
            (c) => painter.paint(c, const Size.square(_petSize)),
          );
        }
      }
      // Same proportions as the rug in RoomBackdropPainter (118×62 with a
      // 100×50 border), scaled to 320×168.
      const k = 320 / 236;
      await _write(widgetRugImage, const Size(320, 168), (c) {
        const centre = Offset(160, 84);
        c
          ..drawOval(
            Rect.fromCenter(center: centre, width: 236 * k, height: 124 * k),
            Paint()..color = RoomBackdropPainter.rug,
          )
          ..drawOval(
            Rect.fromCenter(center: centre, width: 200 * k, height: 100 * k),
            Paint()
              ..color = RoomBackdropPainter.rugBorder
              ..style = PaintingStyle.stroke
              ..strokeWidth = 4 * k,
          );
      });
    });
  }, skip: !run);
}
