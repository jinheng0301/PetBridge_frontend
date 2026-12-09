import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/analytics/analytics.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/storage/prefs_store.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/pet/presentation/pet_catalog.dart';
import 'package:petbridge/features/pet/presentation/pet_view.dart';
import 'package:petbridge/features/push/application/push_status.dart';
import 'package:petbridge/features/push/data/push_platform.dart';

bool _asking = false;

/// Shows the push explainer (design 6.3) unless it was shown before on
/// this installation or the system already allows notifications. It is
/// marked shown as soon as it appears, so it never shows twice. "Sure"
/// brings up the system prompt.
Future<void> maybeAskForPush(BuildContext context, WidgetRef ref) async {
  if (_asking) return;
  _asking = true;
  try {
    final prefs = ref.read(prefsStoreProvider);
    if (await prefs.pushPromptShown()) return;
    final platform = ref.read(pushPlatformProvider);
    final analytics = ref.read(analyticsProvider);
    final permission = await platform.permission();
    await prefs.setPushPromptShown();
    if (permission == PushPermission.granted) return;
    if (!context.mounted) return;
    final session = ref.read(sessionControllerProvider);
    final petType = session is SessionReady ? session.me.petType : null;
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PushPromptDialog(petType: petType),
    );
    if (ok != true) return;
    final result = await platform.requestPermission();
    analytics.log(
      AnalyticsEvent.pushPermissionResult(
        granted: result == PushPermission.granted,
      ),
    );
    if (context.mounted) {
      await ref.read(pushStatusProvider.notifier).recheck();
    }
  } on Object catch (e) {
    // Never let asking break the page it was asked from.
    debugPrint('push: could not ask ($e)');
  } finally {
    _asking = false;
  }
}

/// The explainer itself: the user's sleeping pet, what pushes say, and
/// "Sure" / "Not now". Pops `true` for "Sure".
class PushPromptDialog extends StatelessWidget {
  const new({super.key, this.petType});

  final String? petType;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final pet = petType;
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (pet != null && isKnownPet(pet))
              ExcludeSemantics(
                child: PetView(petType: pet, size: 64, pose: PetPose.sleep),
              ),
            const SizedBox(height: 12),
            Text(
              l.push_prompt_title,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l.push_prompt_body,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(l.push_prompt_ok),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l.push_prompt_later),
            ),
          ],
        ),
      ),
    );
  }
}

/// Asks for pushes once [when] is true, after the frame; for the room tab,
/// so people who joined a room before F5a are asked too (design 6.3).
class AskForPushWhen extends ConsumerStatefulWidget {
  const new({required this.when, required this.child, super.key});

  final bool when;
  final Widget child;

  @override
  ConsumerState<AskForPushWhen> createState() => _AskForPushWhenState();
}

class _AskForPushWhenState extends ConsumerState<AskForPushWhen> {
  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(AskForPushWhen old) {
    super.didUpdateWidget(old);
    if (widget.when && !old.when) _schedule();
  }

  void _schedule() {
    if (!widget.when) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(maybeAskForPush(context, ref));
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
