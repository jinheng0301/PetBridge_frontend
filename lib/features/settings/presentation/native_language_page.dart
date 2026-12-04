import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/config/error_codes.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/onboarding/application/locale_resolver.dart';
import 'package:petbridge/features/settings/presentation/language_sheet.dart';

/// `/home/me/native-language`: the language messages are translated into
/// (language detection spec 7.1). A change is confirmed first and allowed
/// once every 30 days; while the server says it cannot change yet, the list
/// is read-only. The UI language is a separate setting and stays as it is.
class NativeLanguagePage extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<NativeLanguagePage> createState() => _NativeLanguagePageState();
}

class _NativeLanguagePageState extends ConsumerState<NativeLanguagePage> {
  bool _saving = false;

  Future<void> _pick(String tag) async {
    final l = AppLocalizations.of(context);
    final name = languageName(tag);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.native_language_confirm_title(name)),
        content: Text(l.native_language_confirm_body(name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.native_language_confirm_ok),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final controller = ref.read(sessionControllerProvider.notifier);
    setState(() => _saving = true);
    try {
      await controller.changeNativeLang(tag);
    } on AppFailure catch (f) {
      messenger.showSnackBar(SnackBar(content: Text(localizedError(l, f))));
      if (f.code == 'NATIVE_LANG_COOLDOWN') {
        // Another device changed it: show the server's date from now on.
        try {
          await controller.refreshMe();
        } on AppFailure {
          // The snack bar already said why; the row stays as it was.
        }
      }
      if (mounted) setState(() => _saving = false);
      return;
    }
    await navigator.maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final me = switch (ref.watch(sessionControllerProvider)) {
      SessionReady(:final me) => me,
      _ => null,
    };
    final next = me?.nativeLangNextChangeAt;
    final current = me?.nativeLang;
    final locked = next != null || _saving || me == null;
    return Scaffold(
      appBar: AppBar(title: Text(l.settings_native_language)),
      body: ListView(
        children: [
          for (final tag in kAppLanguageTags)
            ListTile(
              key: Key('native-lang-$tag'),
              title: Text(languageName(tag)),
              trailing: tag == current ? const Icon(Icons.check) : null,
              enabled: !locked || tag == current,
              onTap: locked || tag == current ? null : () => _pick(tag),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Text(
              next == null
                  ? l.settings_native_language_hint
                  : l.settings_native_language_next(formatDay(l, next)),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
