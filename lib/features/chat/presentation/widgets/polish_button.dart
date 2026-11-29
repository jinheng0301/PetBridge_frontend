import 'package:material_ui/material_ui.dart';
import 'package:petbridge/config/error_codes.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';

/// "Polish with AI" under a message (spec 6.5). One call per tap: while it
/// runs the button is off. If it fails the button comes back and the error
/// is shown.
class PolishButton extends StatefulWidget {
  const new({required this.onPolish, super.key});

  final Future<void> Function() onPolish;

  @override
  State<PolishButton> createState() => _PolishButtonState();
}

class _PolishButtonState extends State<PolishButton> {
  bool _busy = false;

  Future<void> _polish() async {
    if (_busy) return;
    // Before the gap: the card may be gone when the call ends.
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await widget.onPolish();
    } on AppFailure catch (f) {
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(localizedError(l, f))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Semantics(
        button: true,
        enabled: !_busy,
        child: TextButton.icon(
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: _busy ? null : _polish,
          icon: const Icon(Icons.auto_awesome, size: 18),
          label: Text(_busy ? l.chat_polishing : l.chat_polish_button),
        ),
      ),
    );
  }
}
