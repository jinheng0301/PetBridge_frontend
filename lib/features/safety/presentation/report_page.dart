import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/config/error_codes.dart';
import 'package:petbridge/core/analytics/analytics.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/room/application/room_view.dart';
import 'package:petbridge/features/room/presentation/room_member_name.dart';
import 'package:petbridge/features/safety/application/blocks.dart';
import 'package:petbridge/features/safety/application/report_reason.dart';
import 'package:petbridge/features/safety/data/safety_repository.dart';

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  caseSensitive: false,
);

/// The longest note, in characters (runes), as the server counts them.
const reportNoteMax = 500;

/// `/report`: report [targetUserId] in [roomId], about [messageId] when
/// set. After a report it offers to block them too. Closes itself when
/// the ids are not valid.
class ReportPage extends ConsumerStatefulWidget {
  const new({
    required this.targetUserId,
    required this.roomId,
    this.messageId,
    super.key,
  });

  final String targetUserId;
  final String roomId;
  final String? messageId;

  @override
  ConsumerState<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends ConsumerState<ReportPage> {
  final _note = TextEditingController();
  ReportReason? _reason;
  bool _busy = false;
  String? _error;

  bool get _valid =>
      _uuid.hasMatch(widget.targetUserId) &&
      _uuid.hasMatch(widget.roomId) &&
      (widget.messageId == null || _uuid.hasMatch(widget.messageId!));

  int get _noteLength => _note.text.trim().runes.length;

  @override
  void initState() {
    super.initState();
    _note.addListener(() => setState(() {}));
    if (!_valid) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _close();
      });
    }
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _close() => context.canPop() ? context.pop() : context.go(Routes.home);

  String _name(AppLocalizations l) {
    final view = ref.read(roomViewProvider(widget.roomId));
    final member = view?.members
        .where((m) => m.userId == widget.targetUserId)
        .firstOrNull;
    return member == null ? l.safety_someone : memberDisplayName(l, member);
  }

  Future<void> _submit() async {
    final reason = _reason;
    if (reason == null) return;
    final l = AppLocalizations.of(context);
    // Read now: the page may be gone by the time the report is in.
    final analytics = ref.read(analyticsProvider);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(safetyRepositoryProvider)
          .report(
            targetUserId: widget.targetUserId,
            roomId: widget.roomId,
            messageId: widget.messageId,
            reason: reason,
            note: _note.text,
          );
    } on AppFailure catch (f) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = f.status == 429
            ? l.safety_report_daily_limit
            : localizedError(l, f);
      });
      return;
    }
    analytics.log(
      AnalyticsEvent.reportSubmitted(
        target: widget.messageId == null ? 'user' : 'message',
        reason: reason.wire,
      ),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    await _afterReport(l);
  }

  Future<void> _afterReport(AppLocalizations l) async {
    final blocked = ref.read(isBlockedProvider(widget.targetUserId));
    final block = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(l.safety_report_done_title),
        content: Text(
          blocked ? l.safety_report_done_body : l.safety_report_done_ask,
        ),
        actions: blocked
            ? [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(MaterialLocalizations.of(context).okButtonLabel),
                ),
              ]
            : [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(l.safety_not_now),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(l.safety_block),
                ),
              ],
      ),
    );
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    if (block ?? false) {
      try {
        await ref
            .read(blocksProvider.notifier)
            .block(widget.targetUserId, nickname: _nickname());
        messenger.showSnackBar(SnackBar(content: Text(l.safety_blocked_toast)));
      } on AppFailure catch (f) {
        // The report went through; only the block did not.
        messenger.showSnackBar(SnackBar(content: Text(localizedError(l, f))));
      }
    }
    if (mounted) _close();
  }

  String? _nickname() => ref
      .read(roomViewProvider(widget.roomId))
      ?.members
      .where((m) => m.userId == widget.targetUserId)
      .firstOrNull
      ?.nickname;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (!_valid) return const Scaffold();
    // Loads the block list now, so the dialog after the report knows.
    ref.watch(isBlockedProvider(widget.targetUserId));
    final tooLong = _noteLength > reportNoteMax;
    final canSubmit = _reason != null && !tooLong && !_busy;
    return Scaffold(
      appBar: AppBar(title: Text(l.safety_report_title(_name(l)))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (widget.messageId != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  l.safety_report_with_message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            RadioGroup<ReportReason>(
              groupValue: _reason,
              onChanged: (r) => setState(() => _reason = r),
              child: Column(
                children: [
                  for (final r in ReportReason.values)
                    RadioListTile<ReportReason>(
                      value: r,
                      title: Text(_reasonText(l, r)),
                      contentPadding: EdgeInsets.zero,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _note,
              minLines: 3,
              maxLines: 6,
              enabled: !_busy,
              decoration: InputDecoration(
                hintText: l.safety_note_hint,
                border: const OutlineInputBorder(),
                errorText: tooLong ? '' : null,
              ),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                '$_noteLength/$reportNoteMax',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: tooLong
                      ? theme.colorScheme.error
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            if (_error case final error?) ...[
              const SizedBox(height: 8),
              Text(error, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: FilledButton(
                key: const Key('report-submit'),
                onPressed: canSubmit ? _submit : null,
                child: _busy
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l.safety_submit),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _reasonText(AppLocalizations l, ReportReason r) => switch (r) {
  ReportReason.harassment => l.safety_reason_harassment,
  ReportReason.spam => l.safety_reason_spam,
  ReportReason.sexual => l.safety_reason_sexual,
  ReportReason.selfHarm => l.safety_reason_self_harm,
  ReportReason.minorSafety => l.safety_reason_minor_safety,
  ReportReason.other => l.safety_reason_other,
};
