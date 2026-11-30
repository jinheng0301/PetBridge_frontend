import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Maps the room's 270×470 design canvas (the one `RoomBackdropPainter`
/// draws on) onto real pixels: [sx], [sy] stretch with the scene, [s] keeps
/// round things round.
class DecorScale {
  const new(this.sx, this.sy);

  final double sx;
  final double sy;

  double get s => math.min(sx, sy);

  Offset o(double x, double y) => Offset(x * sx, y * sy);

  Rect r(double x, double y, double w, double h) =>
      Rect.fromLTWH(x * sx, y * sy, w * sx, h * sy);
}

/// Paints one decoration in design coordinates.
typedef DecorPaint = void Function(Canvas canvas, DecorScale s);

/// Small drawing kit over a canvas in design coordinates.
class _Pen {
  new(this.c, this.k);

  final Canvas c;
  final DecorScale k;

  Paint _fill(Color color) => Paint()..color = color;

  Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width * k.s
    ..strokeCap = StrokeCap.round;

  void rect(
    double x,
    double y,
    double w,
    double h,
    Color color, [
    double r = 0,
  ]) => c.drawRRect(
    RRect.fromRectAndRadius(k.r(x, y, w, h), Radius.circular(r * k.s)),
    _fill(color),
  );

  void rectStroke(
    double x,
    double y,
    double w,
    double h,
    Color color,
    double width, [
    double r = 0,
  ]) => c.drawRRect(
    RRect.fromRectAndRadius(k.r(x, y, w, h), Radius.circular(r * k.s)),
    _stroke(color, width),
  );

  void circle(double cx, double cy, double radius, Color color) =>
      c.drawCircle(k.o(cx, cy), radius * k.s, _fill(color));

  void ring(double cx, double cy, double radius, Color color, double width) =>
      c.drawCircle(k.o(cx, cy), radius * k.s, _stroke(color, width));

  void oval(double cx, double cy, double rx, double ry, Color color) =>
      c.drawOval(
        Rect.fromCenter(
          center: k.o(cx, cy),
          width: 2 * rx * k.sx,
          height: 2 * ry * k.sy,
        ),
        _fill(color),
      );

  void line(
    double x1,
    double y1,
    double x2,
    double y2,
    Color color,
    double w,
  ) => c.drawLine(k.o(x1, y1), k.o(x2, y2), _stroke(color, w));

  void poly(List<(double, double)> points, Color color) {
    final p = Path()..moveTo(points.first.$1 * k.sx, points.first.$2 * k.sy);
    for (final (x, y) in points.skip(1)) {
      p.lineTo(x * k.sx, y * k.sy);
    }
    c.drawPath(p..close(), _fill(color));
  }

  /// A quadratic curve from (x1, y1) through control (cx, cy) to (x2, y2).
  void curve(
    double x1,
    double y1,
    double cx,
    double cy,
    double x2,
    double y2,
    Color color,
    double width,
  ) => c.drawPath(
    Path()
      ..moveTo(x1 * k.sx, y1 * k.sy)
      ..quadraticBezierTo(cx * k.sx, cy * k.sy, x2 * k.sx, y2 * k.sy),
    _stroke(color, width),
  );
}

const _wood = Color(0xFFC98A5A);
const _shelfWood = Color(0xFFB97C4E);
const _darkWood = Color(0xFF8A6A4A);
const _ink = Color(0xFF5A4636);
const _cord = Color(0xFF7A5A3A);
const _yellow = Color(0xFFFFD36E);
const _pink = Color(0xFFFF9AA2);
const _blue = Color(0xFF9AD0F5);
const _green = Color(0xFF9CCB8E);
const _lilac = Color(0xFFC3B1E1);

void _wallClock(Canvas c, DecorScale k) => _Pen(c, k)
  ..circle(222, 100, 14, const Color(0xFFFFFFFF))
  ..ring(222, 100, 14, _wood, 3)
  ..line(222, 100, 222, 91, _ink, 2)
  ..line(222, 100, 228, 103, _ink, 2)
  ..circle(222, 100, 1.6, _ink);

void _pictureFrame(Canvas c, DecorScale k) => _Pen(c, k)
  ..rect(20, 80, 32, 24, _wood, 3)
  ..rect(24, 84, 24, 16, const Color(0xFFFFE7A8), 1)
  ..poly([(24, 100), (32, 90), (38, 96), (42, 92), (48, 100)], _green)
  ..circle(43, 88, 2, _pink);

void _floorLamp(Canvas c, DecorScale k) => _Pen(c, k)
  ..circle(66, 172, 16, const Color(0x73FFE9A8))
  ..rect(64.5, 178, 3, 72, _darkWood)
  ..oval(66, 250, 9, 3, _darkWood)
  ..poly([(56, 178), (76, 178), (72, 162), (60, 162)], const Color(0xFFFFD98A));

void _stringLights(Canvas c, DecorScale k) {
  final pen = _Pen(c, k)..curve(72, 76, 135, 104, 198, 76, _cord, 1.2);
  const bulbs = [
    (86.0, 83.0, _yellow),
    (102.0, 88.0, _pink),
    (118.0, 91.0, _blue),
    (135.0, 92.0, _yellow),
    (152.0, 91.0, _pink),
    (168.0, 88.0, _blue),
    (184.0, 83.0, _yellow),
  ];
  for (final (x, y, color) in bulbs) {
    pen.circle(x, y, 3, color);
  }
}

void _pottedTree(Canvas c, DecorScale k) => _Pen(c, k)
  ..rect(247, 200, 4, 28, _darkWood)
  ..circle(249, 188, 15, const Color(0xFF6FAF63))
  ..circle(239, 200, 9, const Color(0xFF7DB86E))
  ..circle(259, 199, 9, const Color(0xFF7DB86E))
  ..rect(238, 226, 22, 24, const Color(0xFFD98E6A), 4);

void _wallMap(Canvas c, DecorScale k) => _Pen(c, k)
  ..rect(102, 162, 66, 40, const Color(0xFFDDEFF7), 4)
  ..rectStroke(102, 162, 66, 40, _wood, 2, 4)
  ..oval(116, 177, 7, 7, _green)
  ..oval(136, 178, 9, 10, _green)
  ..oval(155, 183, 6, 7, _green);

void _wovenBasket(Canvas c, DecorScale k) => _Pen(c, k)
  ..curve(14, 436, 28, 422, 42, 436, const Color(0xFFB98A4C), 3)
  ..poly([(10, 436), (46, 436), (42, 458), (14, 458)], const Color(0xFFD7A867))
  ..line(12, 443, 44, 443, const Color(0xFFB98A4C), 1.5)
  ..line(13, 450, 43, 450, const Color(0xFFB98A4C), 1.5)
  ..circle(24, 433, 4, const Color(0xFFFFB3C1));

void _bookshelf(Canvas c, DecorScale k) => _Pen(c, k)
  ..rect(196, 178, 36, 70, _shelfWood, 3)
  ..rect(199, 181, 30, 64, const Color(0xFF9A6440))
  ..rect(199, 200, 30, 3, _shelfWood)
  ..rect(199, 222, 30, 3, _shelfWood)
  ..rect(201, 186, 5, 14, _pink)
  ..rect(207, 188, 4, 12, _blue)
  ..rect(212, 185, 6, 15, _yellow)
  ..rect(202, 208, 6, 14, _green)
  ..rect(209, 210, 4, 12, _lilac)
  ..rect(219, 230, 7, 15, const Color(0xFFF7B7A3));

void _mailbox(Canvas c, DecorScale k) {
  _Pen(c, k).rect(179, 220, 4, 30, _darkWood);
  final body = Path()
    ..moveTo(170 * k.sx, 222 * k.sy)
    ..lineTo(170 * k.sx, 212 * k.sy)
    ..arcToPoint(
      Offset(192 * k.sx, 212 * k.sy),
      radius: Radius.elliptical(11 * k.sx, 8 * k.sy),
    )
    ..lineTo(192 * k.sx, 222 * k.sy)
    ..close();
  c.drawPath(body, Paint()..color = const Color(0xFFE86B5A));
  _Pen(c, k)
    ..rect(190, 206, 2, 12, _ink)
    ..rect(190, 206, 7, 5, _yellow);
}

void _yarnBall(Canvas c, DecorScale k) => _Pen(c, k)
  ..curve(236, 452, 226, 458, 222, 452, _blue, 2)
  ..circle(246, 446, 11, _blue)
  ..curve(237, 441, 246, 452, 255, 441, const Color(0xFF6FB6E8), 1.6)
  ..curve(236, 448, 246, 438, 256, 449, const Color(0xFF6FB6E8), 1.6);

void _recordPlayer(Canvas c, DecorScale k) => _Pen(c, k)
  ..rect(14, 228, 36, 22, _shelfWood, 2)
  ..rect(16, 218, 32, 10, _darkWood, 2)
  ..oval(31, 218, 12, 3.5, const Color(0xFF333333))
  ..circle(31, 218, 2, _pink);

void _windChime(Canvas c, DecorScale k) => _Pen(c, k)
  ..line(196, 64, 196, 74, _cord, 1)
  ..oval(196, 75, 7, 2.5, _blue)
  ..line(191, 76, 191, 90, _lilac, 2.4)
  ..line(196, 76, 196, 94, _lilac, 2.4)
  ..line(201, 76, 201, 88, _lilac, 2.4);

/// How each known decoration is drawn, in the room's design coordinates
/// (frontend TRD 11.5; spec 5.3).
const Map<String, DecorPaint> decorArt = {
  'wall_clock': _wallClock,
  'picture_frame': _pictureFrame,
  'floor_lamp': _floorLamp,
  'string_lights': _stringLights,
  'potted_tree': _pottedTree,
  'wall_map': _wallMap,
  'woven_basket': _wovenBasket,
  'bookshelf': _bookshelf,
  'mailbox': _mailbox,
  'yarn_ball': _yarnBall,
  'record_player': _recordPlayer,
  'wind_chime': _windChime,
};

/// Each decoration's box in design coordinates, with a little margin: the
/// decorations page scales it into a cell, the unlock card flies to it.
const Map<String, Rect> decorBounds = {
  'wall_clock': Rect.fromLTWH(206, 84, 32, 32),
  'picture_frame': Rect.fromLTWH(16, 76, 40, 32),
  'floor_lamp': Rect.fromLTWH(30, 156, 72, 98),
  'string_lights': Rect.fromLTWH(70, 72, 130, 26),
  'potted_tree': Rect.fromLTWH(220, 170, 50, 82),
  'wall_map': Rect.fromLTWH(100, 160, 70, 44),
  'woven_basket': Rect.fromLTWH(6, 420, 44, 40),
  'bookshelf': Rect.fromLTWH(180, 176, 68, 74),
  'mailbox': Rect.fromLTWH(160, 200, 46, 52),
  'yarn_ball': Rect.fromLTWH(218, 430, 44, 30),
  'record_player': Rect.fromLTWH(8, 210, 48, 44),
  'wind_chime': Rect.fromLTWH(176, 60, 40, 38),
};
