import 'package:material_ui/material_ui.dart';
import 'package:petbridge/config/error_codes.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/chat/application/chat_sender.dart';

/// Where the user writes a message (spec 6.4). Enter starts a new line;
/// only the button sends. The text is trimmed and must be 1 to
/// [ChatSender.maxLength] Unicode characters.
class InputBar extends StatefulWidget {
  const new({
    required this.hint,
    required this.enabled,
    required this.onSend,
    this.disabledReason,
    this.leading,
    this.initialText = '',
    this.onChanged,
    super.key,
  });

  final String hint;

  /// When false nothing can be written; [disabledReason] says why.
  final bool enabled;
  final String? disabledReason;

  /// Gets the trimmed text. The field is already empty by then; if this
  /// throws an [AppFailure] the text comes back (before anything typed
  /// meanwhile, through [onChanged] if the bar is gone) and the error is
  /// shown.
  final Future<void> Function(String text) onSend;

  /// Before the field, e.g. the polish switch.
  final Widget? leading;

  /// The draft to start with.
  final String initialText;

  /// Every change of the text, including the clearing after a send.
  final ValueChanged<String>? onChanged;

  @override
  State<InputBar> createState() => _InputBarState();
}

class _InputBarState extends State<InputBar> {
  late final _controller = TextEditingController(text: widget.initialText);
  late String _lastText = widget.initialText;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _changed() {
    final text = _controller.text;
    if (text == _lastText) return;
    _lastText = text;
    widget.onChanged?.call(text);
    setState(() {});
  }

  /// Characters over the limit; 0 when within it.
  int get _excess {
    final length = _controller.text.trim().runes.length;
    return length > ChatSender.maxLength ? length - ChatSender.maxLength : 0;
  }

  bool get _canSend =>
      widget.enabled && _controller.text.trim().isNotEmpty && _excess == 0;

  Future<void> _send() async {
    if (!_canSend) return;
    final original = _controller.text;
    // Before the gap: the page may be gone when the send fails.
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l = AppLocalizations.of(context);
    final onChanged = widget.onChanged;
    // Cleared before anything is awaited: a second tap finds it empty.
    _controller.clear();
    try {
      await widget.onSend(original.trim());
    } on AppFailure catch (f) {
      // What was typed meanwhile stays, after the text that failed.
      final typed = _lastText;
      final restored = typed.isEmpty ? original : '$original\n$typed';
      if (mounted) {
        _controller.value = TextEditingValue(
          text: restored,
          selection: TextSelection.collapsed(offset: restored.length),
        );
      } else {
        _lastText = restored;
        onChanged?.call(restored);
      }
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(localizedError(l, f))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final excess = _excess;
    final reason = widget.disabledReason;

    final Widget field;
    if (!widget.enabled && reason != null) {
      field = Container(
        constraints: const BoxConstraints(minHeight: 48),
        alignment: AlignmentDirectional.centerStart,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          reason,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      );
    } else {
      field = TextField(
        controller: _controller,
        enabled: widget.enabled,
        keyboardType: TextInputType.multiline,
        textInputAction: TextInputAction.newline,
        minLines: 1,
        maxLines: 5,
        decoration: InputDecoration(
          hintText: widget.hint,
          isDense: true,
          filled: true,
          fillColor: scheme.surfaceContainerHighest,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
      );
    }

    return Material(
      color: scheme.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 4, 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (excess > 0)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: 16,
                    bottom: 4,
                  ),
                  child: Text(
                    l.chat_too_long(excess),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.error,
                    ),
                  ),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  ?widget.leading,
                  Expanded(child: field),
                  IconButton(
                    onPressed: _canSend ? _send : null,
                    tooltip: l.chat_send,
                    icon: const Icon(Icons.send),
                    color: scheme.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
