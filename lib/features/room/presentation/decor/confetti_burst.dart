import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Seven paper pieces that burst up from the middle and fall away each
/// time [tick] grows (spec 5.5, version B). Draws nothing at rest.
class ConfettiBurst extends StatefulWidget {
  const new({required this.tick, required this.size, super.key});

  final int tick;

  /// Width and height of the area the pieces fly in.
  final double size;

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didUpdateWidget(ConfettiBurst old) {
    super.didUpdateWidget(old);
    if (widget.tick > old.tick && !MediaQuery.disableAnimationsOf(context)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => CustomPaint(painter: _ConfettiPainter(_c.value)),
      ),
    ),
  );
}

class _ConfettiPainter extends CustomPainter {
  new(this.t);

  /// 0 → 1 through the burst; 0 and 1 draw nothing.
  final double t;

  static const _colors = [
    Color(0xFFFFD36E),
    Color(0xFFFF9AA2),
    Color(0xFF9AD0F5),
    Color(0xFF9CCB8E),
    Color(0xFFC3B1E1),
    Color(0xFFFF8A5C),
    Color(0xFFFFD36E),
  ];

  /// Where each piece ends up, as a fraction of half the area: fanned out
  /// over the top half.
  static const _spread = [
    (-0.55, -0.62),
    (-0.32, -0.86),
    (0.0, -0.98),
    (0.32, -0.86),
    (0.56, -0.64),
    (-0.72, -0.30),
    (0.74, -0.32),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final half = size.width / 2;
    final centre = size.center(Offset.zero);
    final out = Curves.easeOutCubic.transform((t / 0.45).clamp(0, 1));
    final fall = ((t - 0.45) / 0.55).clamp(0.0, 1.0);
    final fade = 1 - Curves.easeIn.transform(fall);
    final piece = size.width * 0.045;
    for (var i = 0; i < _colors.length; i++) {
      final (dx, dy) = _spread[i];
      final p =
          centre +
          Offset(dx * half * out, dy * half * out + fall * half * 0.35);
      canvas
        ..save()
        ..translate(p.dx, p.dy)
        ..rotate(t * math.pi * 2.4 * (i.isEven ? 1 : -1))
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: piece, height: piece),
            Radius.circular(piece * 0.25),
          ),
          Paint()..color = _colors[i].withValues(alpha: fade),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
