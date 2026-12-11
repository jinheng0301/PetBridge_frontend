import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/chat/application/chat_sender.dart';

/// Shows the sender's [SendNotice]s as snack bars while [child] is on
/// screen. The same notice again within two seconds is not shown again.
class SendNotices extends ConsumerStatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<SendNotices> createState() => _SendNoticesState();
}

class _SendNoticesState extends ConsumerState<SendNotices> {
  static const _repeat = Duration(seconds: 2);

  StreamSubscription<SendNotice>? _notices;
  SendNotice? _last;
  DateTime? _lastAt;

  @override
  void initState() {
    super.initState();
    ref.listenManual(chatSenderProvider, (_, sender) {
      unawaited(_notices?.cancel());
      _notices = sender?.notices.listen(_show);
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    unawaited(_notices?.cancel());
    super.dispose();
  }

  void _show(SendNotice notice) {
    if (!mounted) return;
    final now = ref.read(clockProvider)();
    final lastAt = _lastAt;
    final repeated =
        notice == _last && lastAt != null && now.difference(lastAt) < _repeat;
    _last = notice;
    _lastAt = now;
    if (repeated) return;
    final l = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(switch (notice) {
            SendNotice.polishUsedUp => l.chat_polish_used_up,
            SendNotice.rateLimited => l.chat_rate_limited,
            SendNotice.noticeDaily => l.chat_notice_daily,
            SendNotice.replyDaily => l.chat_reply_daily,
          }),
        ),
      );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
