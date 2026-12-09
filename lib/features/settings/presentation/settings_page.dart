import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/config/legal_links.dart';
import 'package:petbridge/core/analytics/analytics_enabled.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/platform/open_link.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/onboarding/application/locale_resolver.dart';
import 'package:petbridge/features/onboarding/application/ui_locale.dart';
import 'package:petbridge/features/push/application/push_status.dart';
import 'package:petbridge/features/push/data/push_platform.dart';
import 'package:petbridge/features/room/presentation/member_sheet.dart';
import 'package:petbridge/features/safety/application/blocks.dart';
import 'package:petbridge/features/settings/application/export_controller.dart';
import 'package:petbridge/features/settings/presentation/delete_account.dart';
import 'package:petbridge/features/settings/presentation/export_data.dart';
import 'package:petbridge/features/settings/presentation/language_sheet.dart';
import 'package:petbridge/features/widget/application/widget_privacy.dart';

/// Settings (`/home/me/settings`, design 6.8): the app language,
/// notifications, safety and privacy, and the account.
class SettingsPage extends ConsumerWidget {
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
    final links = ref.watch(legalLinksProvider);
    final blockCount = ref.watch(blocksProvider).value?.length;
    final exporting = ref.watch(exportControllerProvider);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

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
      appBar: AppBar(title: Text(l.settings_title)),
      body: ListView(
        children: [
          group(l.settings_group_language),
          ListTile(
            title: Text(l.settings_ui_language),
            trailing: Text(
              '${languageName(localeTag(ref.watch(uiLocaleProvider)))} ›',
              style: muted,
            ),
            onTap: () => showLanguageSheet(context, ref),
          ),
          group(l.settings_group_notifications),
          const _PushRow(),
          const _WidgetPrivacyRow(),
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
          ListTile(
            title: Text(l.settings_export),
            trailing: exporting ? exportProgress : Text('›', style: muted),
            onTap: exporting ? null : () => exportMyData(context, ref),
          ),
          const _AnalyticsRow(),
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

/// "Share usage data" (F6 spec 6.4): on by default; off sends no events.
class _AnalyticsRow extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return SwitchListTile(
      key: const Key('settings-analytics'),
      title: Text(l.settings_analytics),
      subtitle: Text(l.settings_analytics_desc),
      value: ref.watch(analyticsEnabledProvider),
      onChanged: (v) =>
          unawaited(ref.read(analyticsEnabledProvider.notifier).set(v)),
    );
  }
}

/// Widget privacy mode (F5b spec 6.7): nicknames off the home screen widget.
class _WidgetPrivacyRow extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final on = ref.watch(widgetPrivacyProvider).value;
    return SwitchListTile(
      key: const Key('settings-widget-privacy'),
      title: Text(l.settings_widget_privacy),
      subtitle: Text(l.settings_widget_privacy_desc),
      value: on ?? false,
      onChanged: on == null
          ? null
          : (v) => unawaited(ref.read(widgetPrivacyProvider.notifier).set(v)),
    );
  }
}

/// The push switch (design 6.6). When the system blocks notifications it
/// shows off, says so, and offers the system settings.
class _PushRow extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final status = ref.watch(pushStatusProvider).value;
    final blocked = status == PushSwitch.blockedBySystem;
    return SwitchListTile(
      key: const Key('settings-push'),
      title: Text(l.settings_push),
      value: status == PushSwitch.on,
      onChanged: status == null
          ? null
          : (on) =>
                unawaited(ref.read(pushStatusProvider.notifier).setEnabled(on)),
      subtitle: blocked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.settings_push_blocked),
                InkWell(
                  onTap: () => unawaited(
                    ref.read(pushPlatformProvider).openSystemSettings(),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      l.settings_push_open_system,
                      style: TextStyle(color: theme.colorScheme.primary),
                    ),
                  ),
                ),
              ],
            )
          : null,
    );
  }
}
