import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/features/onboarding/application/locale_resolver.dart';
import 'package:petbridge/features/onboarding/application/ui_locale.dart';
import 'package:petbridge/features/onboarding/presentation/pages/lang_page.dart';

/// A language tag's name in its own script; `-` for none or an unknown one.
String languageName(String? tag) => kLanguageNames[tag] ?? '-';

/// Picks the app language among the five; the choice applies at once and
/// is remembered.
Future<void> showLanguageSheet(BuildContext context, WidgetRef ref) async {
  final current = localeTag(ref.read(uiLocaleProvider));
  final tag = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final tag in kAppLanguageTags)
            ListTile(
              title: Text(languageName(tag)),
              trailing: tag == current ? const Icon(Icons.check) : null,
              onTap: () => Navigator.of(context).pop(tag),
            ),
        ],
      ),
    ),
  );
  if (tag == null || tag == current) return;
  await ref.read(uiLocaleProvider.notifier).set(tag);
}
