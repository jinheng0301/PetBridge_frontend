import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/analytics/analytics.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';

/// What a card can show (spec 6.5).
enum CardView { polished, translated, original }

/// Whether [m] has a polish that reads differently from its translation (or,
/// with no translation step, from the original). A text too short to polish
/// comes back from the server equal to the translation (backend TRD 10.3.1);
/// offering it as a view would only look like a polish that failed.
bool _hasDistinctPolish(ChatMessage m) {
  final d = m.delivery;
  if (d == null || d.polish != PolishStatus.done) return false;
  final polished = d.polishedText;
  if (polished == null) return false;
  final sameLang = d.targetLang.toLowerCase() == m.srcLang.toLowerCase();
  final shown = sameLang ? m.text : (d.baseText ?? m.text);
  return polished != shown;
}

/// The views the user may switch between; empty when there is nothing to
/// switch (translation not done, a phrase, no polish and the same language
/// or a translation that equals the original). A polish equal to the text
/// already shown is not a view.
List<CardView> availableViews(ChatMessage m) {
  final d = m.delivery;
  if (d == null || m.kind == MessageKind.phrase) return const [];
  if (d.translation != TranslationStatus.done) return const [];
  final base = d.baseText;
  final polished = _hasDistinctPolish(m);
  final sameLang = d.targetLang.toLowerCase() == m.srcLang.toLowerCase();
  if (sameLang || base == null || base == m.text) {
    return polished ? const [CardView.polished, CardView.original] : const [];
  }
  return [
    if (polished) CardView.polished,
    CardView.translated,
    CardView.original,
  ];
}

/// What shows until the user chooses; `null` for a message without a
/// delivery (the user's own).
CardView? defaultView(ChatMessage m) {
  final d = m.delivery;
  if (d == null) return null;
  if (_hasDistinctPolish(m)) return CardView.polished;
  final sameLang = d.targetLang.toLowerCase() == m.srcLang.toLowerCase();
  if ((m.kind == MessageKind.phrase || !sameLang) &&
      d.translation == TranslationStatus.done &&
      d.baseText != null) {
    return CardView.translated;
  }
  return CardView.original;
}

/// The text of [m] in [view].
String viewText(ChatMessage m, CardView? view) => switch (view) {
  CardView.polished => m.delivery?.polishedText ?? m.text,
  CardView.translated => m.delivery?.baseText ?? m.text,
  _ => m.text,
};

/// The text, the view switcher and the status line of a message, shared by
/// the courier card and the notice card. Which view the user picked is local
/// state; it is dropped when it is no longer available.
class MessageBody extends ConsumerStatefulWidget {
  const new({required this.message, required this.name, super.key});

  final ChatMessage message;

  /// The sender, read out before the text.
  final String name;

  @override
  ConsumerState<MessageBody> createState() => _MessageBodyState();
}

class _MessageBodyState extends ConsumerState<MessageBody> {
  CardView? _chosen;

  CardView? _effective(List<CardView> views) {
    final chosen = _chosen;
    if (chosen != null && views.contains(chosen)) return chosen;
    return defaultView(widget.message);
  }

  @override
  void didUpdateWidget(MessageBody old) {
    super.didUpdateWidget(old);
    final chosen = _chosen;
    if (old.message.id != widget.message.id ||
        (chosen != null && !availableViews(widget.message).contains(chosen))) {
      _chosen = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final m = widget.message;
    final d = m.delivery;
    final views = availableViews(m);
    final view = _effective(views);
    final text = viewText(m, view);
    final status = _statusLine(l, d);
    final skeleton = d?.translation == TranslationStatus.pending;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        MessageText(name: widget.name, text: text),
        if (skeleton) ...[
          const SizedBox(height: 6),
          _Skeleton(color: theme.colorScheme.outlineVariant),
        ],
        if (status != null) ...[
          const SizedBox(height: 6),
          Text(
            status,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (views.length >= 2) ...[
          const SizedBox(height: 8),
          SegmentedButton<CardView>(
            showSelectedIcon: false,
            segments: [
              for (final v in views)
                ButtonSegment(
                  value: v,
                  label: Text(
                    _label(l, v, m),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            selected: {?view},
            onSelectionChanged: (s) {
              if (s.first == CardView.original) {
                ref
                    .read(analyticsProvider)
                    .log(const AnalyticsEvent.originalViewed());
              }
              setState(() => _chosen = s.first);
            },
          ),
        ],
      ],
    );
  }
}

/// "Original" names its language when it is not the reader's (language
/// detection spec 7.2), e.g. `Original · English`.
String _label(AppLocalizations l, CardView v, ChatMessage m) => switch (v) {
  CardView.polished => l.chat_view_polished,
  CardView.translated => l.chat_view_translated,
  CardView.original
      when m.delivery != null &&
          m.delivery!.targetLang.toLowerCase() != m.srcLang.toLowerCase() =>
    l.chat_view_original_lang(localizedLanguageName(l, m.srcLang)),
  CardView.original => l.chat_view_original,
};

String? _statusLine(AppLocalizations l, ChatDelivery? d) {
  if (d == null) return null;
  switch (d.translation) {
    case TranslationStatus.pending:
      return l.chat_translating;
    case TranslationStatus.failed:
      return l.chat_translation_failed;
    case TranslationStatus.done:
      return switch (d.polish) {
        PolishStatus.pending => l.chat_polishing,
        PolishStatus.fallback => l.chat_not_polished,
        _ => null,
      };
  }
}

class _Skeleton extends StatelessWidget {
  const new({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      height: 12,
      width: 120,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
    ),
  );
}

/// Message text read out as `sender: text`.
class MessageText extends StatelessWidget {
  const new({required this.name, required this.text, this.style, super.key});

  final String name;
  final String text;

  /// Defaults to the body text style.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: '$name: $text',
    excludeSemantics: true,
    child: Text(text, style: style ?? Theme.of(context).textTheme.bodyLarge),
  );
}

/// [tag]'s name in the UI language (`英语` in Chinese); an unknown tag as is.
String localizedLanguageName(AppLocalizations l, String tag) => switch (tag) {
  'en' => l.lang_name_en,
  'ja' => l.lang_name_ja,
  'ko' => l.lang_name_ko,
  'zh-Hans' => l.lang_name_zh_Hans,
  'zh-Hant' => l.lang_name_zh_Hant,
  _ => tag,
};
