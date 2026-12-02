import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/platform/open_link.dart';

/// "By logging in you agree to the Terms and Privacy Policy", each name a
/// link. An empty [terms] or [privacy] leaves that link out; with neither
/// there is no line at all.
class ConsentLine extends ConsumerStatefulWidget {
  const new({required this.terms, required this.privacy, super.key});

  final String terms;
  final String privacy;

  @override
  ConsumerState<ConsentLine> createState() => _ConsentLineState();
}

class _ConsentLineState extends ConsumerState<ConsentLine> {
  final _recognizers = <TapGestureRecognizer>[];

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  TapGestureRecognizer _open(String url) {
    final r = TapGestureRecognizer()
      ..onTap = () => unawaited(ref.read(openLinkProvider)(Uri.parse(url)));
    _recognizers.add(r);
    return r;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final links = [
      if (widget.terms.isNotEmpty)
        (marker: '\u0001', name: l.login_terms_link, url: widget.terms),
      if (widget.privacy.isNotEmpty)
        (marker: '\u0002', name: l.login_privacy_link, url: widget.privacy),
    ];
    if (links.isEmpty) return const SizedBox.shrink();
    final sentence = links.length == 2
        ? l.login_consent_both(links[0].marker, links[1].marker)
        : l.login_consent_one(links[0].marker);

    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
    final theme = Theme.of(context);
    final linkStyle = TextStyle(color: theme.colorScheme.primary);
    final spans = <InlineSpan>[];
    var rest = sentence;
    while (rest.isNotEmpty) {
      final hits = [
        for (final link in links)
          if (rest.contains(link.marker))
            (at: rest.indexOf(link.marker), link: link),
      ]..sort((a, b) => a.at.compareTo(b.at));
      if (hits.isEmpty) {
        spans.add(TextSpan(text: rest));
        break;
      }
      final hit = hits.first;
      if (hit.at > 0) spans.add(TextSpan(text: rest.substring(0, hit.at)));
      spans.add(
        TextSpan(
          text: hit.link.name,
          style: linkStyle,
          recognizer: _open(hit.link.url),
        ),
      );
      rest = rest.substring(hit.at + hit.link.marker.length);
    }
    return Text.rich(
      TextSpan(children: spans),
      key: const Key('consent-line'),
      textAlign: TextAlign.center,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
