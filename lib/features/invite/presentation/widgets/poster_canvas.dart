import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/invite/application/invite_code.dart';
import 'package:petbridge/features/pet/presentation/pet_catalog.dart';
import 'package:petbridge/features/pet/presentation/pet_view.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// The share poster at its logical size, 360×480. Captured at
/// `pixelRatio: 3` it becomes 1080×1440.
class PosterCanvas extends StatelessWidget {
  const new({
    required this.petType,
    required this.code,
    required this.memberCount,
    required this.capacity,
    required this.others,
    required this.empty,
    required this.link,
    super.key,
  });

  static const size = Size(360, 480);

  final String petType;

  /// 8 characters, no hyphen.
  final String code;
  final int memberCount;
  final int capacity;

  /// The other members' pets for the row; `null` is a type this app does
  /// not know, drawn like an empty seat.
  final List<String?> others;

  /// Seats still open, drawn as dashed outlines.
  final int empty;

  /// The QR content, `{SHARE_BASE_URL}/j/{code}`.
  final String link;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SizedBox.fromSize(
      size: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [scheme.primaryContainer, scheme.surface],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: Column(
            children: [
              Text(
                l.share_headline,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              if (isKnownPet(petType))
                PetView(petType: petType, size: 130, animate: false)
              else
                const SizedBox.square(dimension: 130),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final (i, pet) in [
                    ...others,
                    for (var e = 0; e < empty; e++) null,
                  ].indexed) ...[
                    if (i > 0) const SizedBox(width: 8),
                    KeyedSubtree(
                      key: ValueKey('seat-$i'),
                      child: pet != null
                          ? PetView(
                              key: const Key('poster-pal'),
                              petType: pet,
                              size: 52,
                              animate: false,
                            )
                          : _EmptySeat(
                              key: i < others.length
                                  ? const Key('poster-pal')
                                  : const Key('poster-empty'),
                              color: scheme.outline,
                            ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              Text(
                others.isEmpty ? l.share_slots_left(empty) : l.share_pals,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // One line; shrinks rather than wraps.
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            formatCode(code),
                            maxLines: 1,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontFamily: 'monospace',
                              letterSpacing: 2,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          memberCount < capacity
                              ? l.share_room_count_left(
                                  memberCount,
                                  capacity,
                                  capacity - memberCount,
                                )
                              : l.share_room_count(memberCount, capacity),
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  ColoredBox(
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: QrImageView(
                        data: link,
                        size: 112,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// An open seat in the poster's row: a dashed pet-shaped outline with "?".
class _EmptySeat extends StatelessWidget {
  const new({required this.color, super.key});

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 52,
    height: 46,
    child: CustomPaint(
      painter: _DashedSeatPainter(color),
      child: Center(
        child: Text(
          '?',
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ),
  );
}

class _DashedSeatPainter extends CustomPainter {
  const new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(1);
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          rect,
          topLeft: Radius.elliptical(rect.width / 2, rect.height / 2),
          topRight: Radius.elliptical(rect.width / 2, rect.height / 2),
          bottomLeft: Radius.elliptical(rect.width / 2, rect.height * .44),
          bottomRight: Radius.elliptical(rect.width / 2, rect.height * .44),
        ),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final metric in outline.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 9) {
        canvas.drawPath(metric.extractPath(d, d + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedSeatPainter old) => old.color != color;
}

/// PNG bytes of the [RepaintBoundary] under [boundaryKey], at 3× its
/// logical size. Waits for a pending frame so the poster is laid out.
Future<Uint8List> capturePng(GlobalKey boundaryKey) async {
  final scheduler = SchedulerBinding.instance;
  if (scheduler.hasScheduledFrame ||
      scheduler.schedulerPhase != SchedulerPhase.idle) {
    await scheduler.endOfFrame;
  }
  final boundary =
      boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: 3);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}
