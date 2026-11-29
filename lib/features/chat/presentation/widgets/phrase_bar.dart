import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/config/error_codes.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/chat/application/chat_sender.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/application/phrases_provider.dart';

/// The quick phrases (spec 6.10) in a row above the input bar. A tap sends
/// the phrase at once, in the user's own language; the server translates it
/// by id. Off when the input bar is.
class PhraseBar extends ConsumerWidget {
  const new({required this.conversation, required this.enabled, super.key});

  final Conversation conversation;
  final bool enabled;

  Future<void> _send(
    BuildContext context,
    WidgetRef ref,
    Phrase phrase,
    String? lang,
  ) async {
    // Before the gap: the page may be gone when the send fails.
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l = AppLocalizations.of(context);
    final sender = ref.read(chatSenderProvider);
    try {
      if (sender == null) throw const AppFailure(AppFailure.unknown);
      await sender.sendPhrase(conversation, phrase.id, phrase.textFor(lang));
    } on AppFailure catch (f) {
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(localizedError(l, f))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final book = ref.watch(phrasesProvider).value;
    if (book == null) return const SizedBox.shrink();
    final lang = ref.watch(
      sessionControllerProvider.select(
        (s) => s is SessionReady ? s.me.nativeLang : null,
      ),
    );
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: SizedBox(
        height: 52,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          itemCount: book.phrases.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, i) {
            final phrase = book.phrases[i];
            final text = phrase.textFor(lang);
            return Center(
              child: ActionChip(
                label: Text(text),
                onPressed: enabled
                    ? () => _send(context, ref, phrase, lang)
                    : null,
              ),
            );
          },
        ),
      ),
    );
  }
}
