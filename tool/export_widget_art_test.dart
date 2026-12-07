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
      // Backgrounds (spec 11), 480×300, close to a 4×2 widget's shape; the
      // widget crops them to fit, so the sun and moon sit inside the part
      // every launcher keeps.
      await _write(widgetSkyDayImage, const Size(480, 300), (c) {
        c
          ..drawRect(
            const Rect.fromLTWH(0, 0, 480, 300),
            Paint()..color = const Color(0xFFFFE3B3),
          )
          ..drawCircle(
            const Offset(420, 84),
            60,
            Paint()..color = const Color(0x33FFC24B),
          )
          ..drawCircle(
            const Offset(420, 84),
            34,
            Paint()..color = const Color(0xFFFFC24B),
          );
        final cloud = Paint()..color = const Color(0xB3FFFFFF);
        for (final (x, y) in [(60.0, 70.0), (230.0, 50.0)]) {
          c
            ..drawOval(Rect.fromLTWH(x, y, 90, 26), cloud)
            ..drawOval(Rect.fromLTWH(x + 26, y - 14, 50, 32), cloud);
        }
      });
      await _write(widgetSkyNightImage, const Size(480, 300), (c) {
        const sky = Color(0xFF2E3A63);
        c
          ..drawRect(const Rect.fromLTWH(0, 0, 480, 300), Paint()..color = sky)
          ..drawCircle(
            const Offset(420, 84),
            34,
            Paint()..color = const Color(0xFFFFF3B0),
          )
          ..drawCircle(const Offset(404, 74), 30, Paint()..color = sky);
        final star = Paint()..color = const Color(0xFFF1EFE8);
        for (final (x, y, r) in [
          (40.0, 40.0, 3.0),
          (130.0, 90.0, 2.0),
          (210.0, 30.0, 2.5),
          (300.0, 110.0, 2.0),
          (380.0, 50.0, 3.0),
          (470.0, 130.0, 2.0),
          (520.0, 200.0, 2.5),
          (80.0, 220.0, 2.0),
          (250.0, 250.0, 2.5),
          (420.0, 240.0, 2.0),
          (600.0, 260.0, 3.0),
          (160.0, 170.0, 1.5),
        ]) {
          c.drawCircle(Offset(x, y), r, star);
        }
      });
    });
  }, skip: !run);
}
