import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/config/error_codes.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/chat/application/reactions.dart';

/// The reactions under a notice: one chip per emoji someone used, mine
/// highlighted, and a button that offers the fixed six (notice replies
/// spec 5.7). A tap on a chip adds or takes off the user's own.
class ReactionBar extends ConsumerStatefulWidget {
  const new({required this.roomId, required this.messageId, super.key});

  final String roomId;
  final String messageId;

  @override
  ConsumerState<ReactionBar> createState() => _ReactionBarState();
}

class _ReactionBarState extends ConsumerState<ReactionBar> {
  @override
  void initState() {
    super.initState();
    _controller.request(widget.messageId);
  }

  ReactionsController get _controller =>
      ref.read(reactionsProvider(widget.roomId).notifier);

  /// The chip is put back by the controller; a refusal is also said, so the
  /// tap does not look like it did nothing.
  void _toggle(String emoji) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l = AppLocalizations.of(context);
    unawaited(
      _controller.toggle(widget.messageId, emoji).catchError((Object e) {
        final f = e is AppFailure ? e : const AppFailure(AppFailure.unknown);
        messenger
          ?..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(localizedError(l, f))));
      }),
    );
  }

  Future<void> _pick() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            spacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final MapEntry(:key, :value) in reactionEmojis.entries)
                InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => Navigator.of(context).pop(key),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(value, style: const TextStyle(fontSize: 28)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null && mounted) _toggle(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final list = ref.watch(
      reactionsProvider(widget.roomId).select((s) => s[widget.messageId]),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final r in list ?? const <Reaction>[])
            ActionChip(
              label: Text('${reactionEmojis[r.emoji] ?? ''} ${r.count}'),
              visualDensity: VisualDensity.compact,
              backgroundColor: r.mine ? scheme.primaryContainer : null,
              side: r.mine ? BorderSide(color: scheme.primary) : null,
              onPressed: () => _toggle(r.emoji),
            ),
          IconButton(
            tooltip: l.chat_reaction_add,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.add_reaction_outlined, size: 20),
            onPressed: _pick,
          ),
        ],
      ),
    );
  }
}
