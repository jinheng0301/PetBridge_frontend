import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/config/error_codes.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/pet/presentation/pet_catalog.dart';
import 'package:petbridge/features/pet/presentation/pet_view.dart';
import 'package:petbridge/features/settings/application/export_controller.dart';
import 'package:petbridge/features/settings/presentation/export_data.dart';

/// What is left of the grace period, for the come-back page.
String comeBackRemaining(AppLocalizations l, Duration left) {
  if (left <= Duration.zero) return l.account_comeback_due;
  if (left < const Duration(hours: 1)) return l.account_comeback_under_hour;
  return l.account_comeback_left(left.inDays, left.inHours % 24);
}

/// `/come-back`: signed in again while the account waits to be deleted.
/// "I'm staying" restores it; the other button logs out and lets the
/// countdown run.
class ComeBackPage extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ComeBackPage> createState() => _ComeBackPageState();
}

class _ComeBackPageState extends ConsumerState<ComeBackPage> {
  Timer? _tick;
  Timer? _cooldown;
  bool _busy = false;
  bool _waiting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick?.cancel();
    _cooldown?.cancel();
    super.dispose();
  }

  Future<void> _restore() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(sessionControllerProvider.notifier).restore();
      messenger.showSnackBar(SnackBar(content: Text(l.account_welcome_back)));
    } on AppFailure catch (f) {
      if (!mounted) return;
      setState(() {
        _error = f.status == 429 ? l.account_too_often : localizedError(l, f);
      });
      final wait = f.details['retry_after_seconds'];
      if (f.status == 429 && wait is int && wait > 0) {
        setState(() => _waiting = true);
        _cooldown?.cancel();
        _cooldown = Timer(Duration(seconds: wait), () {
          if (mounted) setState(() => _waiting = false);
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _leave() async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l.account_leave_confirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.common_cancel),
          ),
          TextButton(
            key: const Key('come-back-leave-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.account_leave),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await ref.read(sessionControllerProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final session = ref.watch(sessionControllerProvider);
    if (session is! SessionPendingDeletion) return const Scaffold();
    final pet = session.me.petType;
    final left = session.deleteAfter.difference(ref.read(clockProvider)());
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (pet != null && isKnownPet(pet))
                  Center(
                    child: PetView(petType: pet, pose: PetPose.sleep, size: 80),
                  ),
                const SizedBox(height: 16),
                Text(
                  l.account_comeback_title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  comeBackRemaining(l, left),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  height: 48,
                  child: FilledButton(
                    key: const Key('come-back-restore'),
                    onPressed: _busy || _waiting ? null : _restore,
                    child: _busy
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l.account_restore),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    key: const Key('come-back-leave'),
                    onPressed: _busy ? null : _leave,
                    child: Text(l.account_leave),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: ref.watch(exportControllerProvider)
                      ? const Padding(
                          padding: EdgeInsets.all(15),
                          child: exportProgress,
                        )
                      : TextButton(
                          onPressed: () => exportMyData(context, ref),
                          child: Text(l.settings_export),
                        ),
                ),
                if (_error case final error?) ...[
                  const SizedBox(height: 16),
                  Text(
                    error,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
