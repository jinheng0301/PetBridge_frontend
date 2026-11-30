import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/room/application/room_live.dart';

/// How full the energy bar is: energy over the next threshold, full once
/// everything is unlocked (spec decision 1: no per-step segments, so the
/// app does not need the threshold table).
double progressFraction(RoomProgress p) {
  final next = p.nextThreshold;
  if (next == null || next <= 0) return 1;
  return (p.energyTotal / next).clamp(0, 1).toDouble();
}

/// The row under the room's top bar (layout C): the energy pill, which
/// opens the decorations page, and the check-in button.
class EnergyRow extends StatelessWidget {
  const new({
    required this.progress,
    required this.checkedIn,
    required this.busy,
    required this.onCheckIn,
    required this.onOpenDecor,
    super.key,
  });

  final RoomProgress progress;
  final bool checkedIn;
  final bool busy;
  final VoidCallback onCheckIn;
  final VoidCallback onOpenDecor;

  static const _ink = Color(0xFF5A4636);
  static const _muted = Color(0xFF8A7A6C);
  static const _pill = Color(0xEBFFFFFF);
  static const _track = Color(0xFFF0E2D2);
  static const _orange = Color(0xFFFF8A5C);
  static const _done = Color(0xFFE6DDD3);
  static const _barTween = Duration(milliseconds: 400);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final next = progress.nextThreshold;
    final small = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: _muted);
    final calm = MediaQuery.disableAnimationsOf(context);
    final label = next == null
        ? l.room_energy_semantics_all(progress.energyTotal)
        : l.room_energy_semantics(progress.energyTotal, next);

    final pill = Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        key: const Key('room-energy'),
        onTap: onOpenDecor,
        customBorder: const StadiumBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(
            child: Material(
              color: _pill,
              shape: const StadiumBorder(),
              elevation: 1,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 7, 12, 7),
                child: Row(
                  children: [
                    const Icon(Icons.bolt, size: 16, color: _orange),
                    const SizedBox(width: 4),
                    Expanded(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(end: progressFraction(progress)),
                        duration: calm ? Duration.zero : _barTween,
                        curve: Curves.easeOut,
                        builder: (_, value, _) => ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: value,
                            minHeight: 8,
                            backgroundColor: _track,
                            color: _orange,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      next == null
                          ? '${progress.energyTotal} ✓ ›'
                          : '${progress.energyTotal}/$next ›',
                      style: small,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final enabled = !checkedIn && !busy;
    final button = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Center(
        child: FilledButton(
          key: const Key('room-checkin'),
          onPressed: enabled ? onCheckIn : null,
          style: FilledButton.styleFrom(
            backgroundColor: _orange,
            foregroundColor: Colors.white,
            disabledBackgroundColor: _done,
            disabledForegroundColor: _muted,
            minimumSize: const Size(64, 36),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            tapTargetSize: MaterialTapTargetSize.padded,
            textStyle: const TextStyle(fontWeight: FontWeight.w600),
          ),
          child: busy
              ? const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: _ink),
                )
              : Text(checkedIn ? l.room_checked_in : l.room_checkin),
        ),
      ),
    );

    return Row(
      children: [
        Expanded(child: pill),
        const SizedBox(width: 8),
        button,
      ],
    );
  }
}
