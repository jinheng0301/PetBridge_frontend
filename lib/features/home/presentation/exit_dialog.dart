import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/pet/presentation/pet_catalog.dart';
import 'package:petbridge/features/pet/presentation/pet_view.dart';

/// Asks before Back on a home tab leaves the app. The user's own pet sits on
/// top of the card and plays its cute one-shot when the card pops in and on
/// every tap; the lines are said in the pet's voice. "Stay" is the filled
/// button. Resolves to true only for "See you soon". Without a known pet the
/// card shows a paw instead.
Future<bool> showExitDialog(BuildContext context, {String? petType}) async {
  final ok = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (_, _, _) => ExitDialog(petType: petType),
    transitionBuilder: (_, animation, _, child) => FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeIn,
        ),
        child: child,
      ),
    ),
  );
  return ok ?? false;
}

class ExitDialog extends StatefulWidget {
  const new({this.petType, super.key});

  final String? petType;

  @override
  State<ExitDialog> createState() => _ExitDialogState();
}

class _ExitDialogState extends State<ExitDialog> {
  static const _petSize = 112.0;
  static const _overlap = 56.0;

  var _cuteTick = 0;
  Timer? _hello;

  @override
  void initState() {
    super.initState();
    // Wave hello once the card has popped in.
    _hello = Timer(
      const Duration(milliseconds: 280),
      () => setState(() => _cuteTick++),
    );
  }

  @override
  void dispose() {
    _hello?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pet = widget.petType;
    final known = pet != null && isKnownPet(pet);

    final avatar = Container(
      key: const Key('exit-dialog-pet'),
      width: _petSize + 16,
      height: _petSize + 16,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [scheme.primaryContainer, scheme.surfaceContainerHigh],
        ),
        border: Border.all(color: scheme.surface, width: 4),
      ),
      alignment: Alignment.center,
      child: known
          ? PetView(petType: pet, size: _petSize, cuteTick: _cuteTick)
          : Icon(Icons.pets, size: 56, color: scheme.primary),
    );

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Material(
            type: MaterialType.transparency,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: _overlap),
                  padding: const EdgeInsets.fromLTRB(24, _overlap + 28, 24, 20),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: scheme.shadow.withValues(alpha: 0.18),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l.home_exit_title,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l.home_exit_body,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 24),
                      FilledButton(
                        key: const Key('exit-dialog-stay'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          shape: const StadiumBorder(),
                        ),
                        onPressed: () => Navigator.of(context).pop(false),
                        child: Text(l.home_exit_stay),
                      ),
                      const SizedBox(height: 4),
                      TextButton(
                        key: const Key('exit-dialog-leave'),
                        style: TextButton.styleFrom(
                          minimumSize: const Size.fromHeight(44),
                          shape: const StadiumBorder(),
                          foregroundColor: scheme.onSurfaceVariant,
                        ),
                        onPressed: () => Navigator.of(context).pop(true),
                        child: Text(l.home_exit_leave),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: -8,
                  child: GestureDetector(
                    onTap: known ? () => setState(() => _cuteTick++) : null,
                    child: ExcludeSemantics(child: avatar),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
