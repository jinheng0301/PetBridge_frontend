import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/platform/open_link.dart';
import 'package:petbridge/core/upgrade_required.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/pet/presentation/pet_catalog.dart';
import 'package:petbridge/features/pet/presentation/pet_view.dart';

const _packageId = 'io.github.jinheng0301.petbridge';

/// The Play Store page, tried in order: the store app, then the web page.
final List<Uri> storeLinks = [
  Uri.parse('market://details?id=$_packageId'),
  Uri.parse('https://play.google.com/store/apps/details?id=$_packageId'),
];

/// Covers [child] with [ForceUpdatePage] once [upgradeRequiredProvider] is
/// true. Sits above the router's navigator, so it covers dialogs too; the
/// back button can only pop what is hidden underneath or close the app at
/// the root, never uncover it (F6 spec 6.1).
class UpgradeGate extends ConsumerWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final required = ref.watch(upgradeRequiredProvider);
    // The same tree either way, so the navigator underneath is never
    // remounted when the screen appears.
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(
          excluding: required,
          child: ExcludeFocus(
            excluding: required,
            child: IgnorePointer(ignoring: required, child: child),
          ),
        ),
        if (required) const ForceUpdatePage(),
      ],
    );
  }
}

/// "A new version is here": this version can no longer be used.
class ForceUpdatePage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final session = ref.watch(sessionControllerProvider);
    final pet = switch (session) {
      SessionReady(:final me) => me.petType,
      _ => null,
    };
    return Material(
      color: theme.colorScheme.surface,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (pet != null && isKnownPet(pet))
                  Center(
                    child: ExcludeSemantics(
                      child: PetView(
                        petType: pet,
                        pose: PetPose.sleep,
                        size: 120,
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
                Text(
                  l.update_title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                Text(
                  l.update_body,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 32),
                FilledButton(
                  key: const Key('force-update-button'),
                  onPressed: () => unawaited(_openStore(ref)),
                  child: Text(l.update_button),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openStore(WidgetRef ref) async {
    final open = ref.read(openLinkProvider);
    for (final uri in storeLinks) {
      if (await open(uri)) return;
    }
  }
}
