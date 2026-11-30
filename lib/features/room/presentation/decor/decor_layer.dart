import 'dart:math' as math;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/features/room/application/decor_ids.dart';
import 'package:petbridge/features/room/presentation/decor/decor_art.dart';
import 'package:petbridge/features/room/presentation/room_backdrop.dart';

/// The unlocked decorations on one side of the pets: behind them
/// ([foreground] false) or in the front corners. Stretched over the scene
/// like the backdrop; never takes taps.
class DecorLayer extends StatelessWidget {
  const new({required this.items, required this.foreground, super.key});

  final Set<String> items;
  final bool foreground;

  /// What this layer actually draws, in unlock order.
  List<String> get visibleItems => [
    for (final id in kDecorIds)
      if (items.contains(id) && kForegroundDecor.contains(id) == foreground) id,
  ];

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        painter: _DecorLayerPainter(visibleItems),
        size: Size.infinite,
      ),
    ),
  );
}

class _DecorLayerPainter extends CustomPainter {
  new(this.items);

  final List<String> items;

  @override
  void paint(Canvas canvas, Size size) {
    final k = DecorScale(
      size.width / RoomBackdropPainter.designWidth,
      size.height / RoomBackdropPainter.designHeight,
    );
    for (final id in items) {
      decorArt[id]?.call(canvas, k);
    }
  }

  @override
  bool shouldRepaint(_DecorLayerPainter old) =>
      !setEquals(old.items.toSet(), items.toSet());
}

/// One decoration fitted into this widget's box, centred, for the
/// decorations page and the unlock card. [locked] draws a flat silhouette.
class DecorThumb extends StatelessWidget {
  const new({required this.itemId, this.locked = false, super.key});

  final String itemId;
  final bool locked;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _ThumbPainter(itemId, locked), size: Size.infinite);
}

class _ThumbPainter extends CustomPainter {
  new(this.itemId, this.locked);

  final String itemId;
  final bool locked;

  static const _silhouette = Color(0x295A4636);

  @override
  void paint(Canvas canvas, Size size) {
    final art = decorArt[itemId];
    final bounds = decorBounds[itemId];
    if (art == null || bounds == null) return;
    final k = math.min(size.width / bounds.width, size.height / bounds.height);
    final area = Offset.zero & size;
    if (locked) canvas.saveLayer(area, Paint());
    canvas
      ..save()
      ..translate(
        (size.width - bounds.width * k) / 2 - bounds.left * k,
        (size.height - bounds.height * k) / 2 - bounds.top * k,
      );
    art(canvas, DecorScale(k, k));
    canvas.restore();
    if (locked) {
      canvas
        ..drawRect(
          area,
          Paint()
            ..color = _silhouette
            ..blendMode = BlendMode.srcIn,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ThumbPainter old) =>
      old.itemId != itemId || old.locked != locked;
}
