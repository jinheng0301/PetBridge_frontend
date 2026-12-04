import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/config/error_codes.dart';
import 'package:petbridge/config/legal_links.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/platform/open_link.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/onboarding/application/locale_resolver.dart';
import 'package:petbridge/features/onboarding/application/ui_locale.dart';
import 'package:petbridge/features/pet/presentation/pet_catalog.dart';
import 'package:petbridge/features/pet/presentation/pet_view.dart';
import 'package:petbridge/features/room/presentation/member_sheet.dart';
import 'package:petbridge/features/safety/application/blocks.dart';
import 'package:petbridge/features/settings/presentation/delete_account.dart';
import 'package:petbridge/features/settings/presentation/language_sheet.dart';

/// The Me tab is the settings page: profile, languages, safety and
/// privacy, and the account.
class MeTab extends ConsumerWidget {
  const new({super.key});

  Future<void> _open(BuildContext context, WidgetRef ref, String url) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await ref.read(openLinkProvider)(Uri.parse(url));
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(l.settings_link_failed)));
    }
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.settings_logout_confirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.common_cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.common_logout),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(sessionControllerProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final session = ref.watch(sessionControllerProvider);
    final me = session is SessionReady ? session.me : null;
    final petType = me?.petType;
    final knownPet = petType != null && isKnownPet(petType);
    final links = ref.watch(legalLinksProvider);
    final blockCount = ref.watch(blocksProvider).value?.length;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final subtitle = [?me?.mbti, if (knownPet) petName(l, petType)].join(' · ');

    Widget group(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        title,
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l.home_tab_me)),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                SizedBox.square(
                  dimension: 64,
                  child: knownPet
                      ? PetView(petType: petType, size: 64, animate: false)
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        me?.nickname ?? '-',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge,
                      ),
                      if (subtitle.isNotEmpty) Text(subtitle, style: muted),
                    ],
                  ),
                ),
              ],
            ),
          ),
          group(l.settings_group_language),
          ListTile(
            title: Text(l.settings_ui_language),
            trailing: Text(
              '${languageName(localeTag(ref.watch(uiLocaleProvider)))} ›',
              style: muted,
            ),
            onTap: () => showLanguageSheet(context, ref),
          ),
          ListTile(
            title: Text(l.settings_native_language),
            // The cooldown sentence is long: it goes under the title, so
            // the trailing name fits a phone in every language.
            subtitle: switch (me?.nativeLangNextChangeAt) {
              final next? => Text(
                l.settings_native_language_next(formatDay(l, next)),
                style: muted,
              ),
              null => null,
            },
            trailing: Text('${languageName(me?.nativeLang)} ›', style: muted),
            onTap: () => context.push(Routes.nativeLanguage),
          ),
          group(l.settings_group_safety),
          ListTile(
            key: const Key('settings-blocks'),
            title: Text(l.settings_blocked_list),
            trailing: Text(
              blockCount == null ? '›' : '$blockCount',
              style: muted,
            ),
            onTap: () => context.push(Routes.blocks),
          ),
          if (links.privacy.isNotEmpty)
            ListTile(
              title: Text(l.settings_privacy),
              trailing: const Icon(Icons.open_in_new, size: 18),
              onTap: () => _open(context, ref, links.privacy),
            ),
          if (links.terms.isNotEmpty)
            ListTile(
              title: Text(l.settings_terms),
              trailing: const Icon(Icons.open_in_new, size: 18),
              onTap: () => _open(context, ref, links.terms),
            ),
          group(l.settings_group_account),
          ListTile(
            title: Text(l.common_logout),
            onTap: () => _logout(context, ref),
          ),
          ListTile(
            title: Text(
              l.settings_delete_account,
              style: const TextStyle(color: roomDanger),
            ),
            onTap: () => confirmAndDeleteAccount(context, ref),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
