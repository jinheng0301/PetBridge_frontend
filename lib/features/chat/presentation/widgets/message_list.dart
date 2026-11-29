import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/config/error_codes.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/chat_sync.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/application/conversation_entries.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';

/// Builds one line. [deliver] is set for live arrivals, on their first
/// build only.
typedef ChatEntryBuilder = Widget Function(
  BuildContext context,
  ChatEntry entry, {
  required bool deliver,
});

/// The lines of a conversation, oldest at the top, opening at the newest
/// (spec 6.4). Fetches the newest page when opened and older pages when
/// scrolled to the top; puts a date between days.
///
/// The sent messages up to the newest one shown first grow upwards from an
/// anchor, everything newer grows downwards, so neither older pages nor new
/// messages move what the user is reading. New messages scroll in when the
/// user is at the bottom; otherwise a button takes them there.
/// How old a message may be to count as a live arrival.
const _liveWindow = Duration(seconds: 15);

class MessageList extends ConsumerStatefulWidget {
  const new({required this.conversation, required this.itemBuilder, super.key});

  final Conversation conversation;
  final ChatEntryBuilder itemBuilder;

  @override
  ConsumerState<MessageList> createState() => _MessageListState();
}

class _MessageListState extends ConsumerState<MessageList>
    with WidgetsBindingObserver {
  static const Key _center = ValueKey('chat-list-center');

  /// How close to the top older messages start to load.
  static const _olderEdge = 300.0;

  /// How close to the bottom counts as being there.
  static const _bottomEdge = 24.0;

  final _scroll = ScrollController();

  List<ChatEntry> _entries = const [];
  bool _loaded = false;

  /// Keys of every entry seen, and of the live arrivals not built yet.
  final _seen = <String>{};
  final _live = <String>{};

  /// Whether entries have been shown: what comes later may be live.
  bool _shownSome = false;

  /// The newest sent message when sent messages were first shown: it and
  /// what is older are above the anchor, the rest below. Older pages are
  /// all above, new messages all below.
  String? _anchor;
  bool _jumpedToEnd = false;

  /// Whether the conversation has been asked for, once a sync exists.
  bool _openStarted = false;
  bool _opening = false;
  AppFailure? _openFailure;

  bool _loadingOlder = false;
  bool _hasOlder = true;

  /// The entries changed while older ones were loading.
  bool _changedWhileLoading = false;

  /// The last page said there is more but is not in the entries yet: asking
  /// again before it is would fetch the one after it, though the user is no
  /// longer at the top once it is in.
  bool _awaitingPage = false;

  /// Set when loading older failed; the next drag by the user clears it.
  bool _olderFailed = false;

  /// Something arrived below while the user was reading further up.
  bool _newBelow = false;

  /// Whether the app is in the foreground (unknown counts as yes).
  bool _foreground = true;

  /// The page this list is on, once known.
  ModalRoute<Object?>? _route;

  bool _wasCurrent = true;

  /// New messages are below what the user is reading: they are not read
  /// until the user gets to them.
  bool _holdRead = false;

  /// The newest sent message shown.
  String? _newestSent;

  @override
  void initState() {
    super.initState();
    final state = WidgetsBinding.instance.lifecycleState;
    _foreground = state == null || state == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
    _scroll.addListener(_onScroll);
    ref
      ..listenManual(
        conversationEntriesProvider(widget.conversation),
        (_, next) => _onEntries(next),
        fireImmediately: true,
      )
      // Opened once, as soon as there is a sync to ask.
      ..listenManual(chatSyncProvider, (_, sync) {
        if (sync != null && !_openStarted) unawaited(_open());
      }, fireImmediately: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    final current = _route?.isCurrent ?? true;
    // The page is on top again.
    if (current && !_wasCurrent) _markRead();
    _wasCurrent = current;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _markRead();
  }

  /// What is on screen is read (spec 6.9): only while the app is in the
  /// foreground and this page is the one on top.
  void _markRead() {
    final id = _newestSent;
    final onTop = _route?.isCurrent ?? true;
    if (id == null || _holdRead || !_foreground || !onTop) return;
    ref.read(chatStoreProvider)?.markRead(widget.conversation, id).ignore();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scroll.dispose();
    super.dispose();
  }

  // --- data ---------------------------------------------------------------

  Future<void> _open() async {
    final sync = ref.read(chatSyncProvider);
    if (sync == null) return;
    _openStarted = true;
    _opening = true;
    if (mounted) setState(() {});
    AppFailure? failure;
    try {
      await sync.openConversation(widget.conversation);
    } on AppFailure catch (f) {
      failure = f;
    }
    if (!mounted) return;
    setState(() {
      _opening = false;
      _openFailure = failure;
    });
    _afterFrame(_maybeLoadOlder);
  }

  void _retryOpen() {
    setState(() => _openFailure = null);
    unawaited(_open());
  }

  Future<void> _maybeLoadOlder() async {
    if (!mounted ||
        _opening ||
        _loadingOlder ||
        _awaitingPage ||
        !_hasOlder ||
        _olderFailed ||
        _entries.isEmpty ||
        !_scroll.hasClients) {
      return;
    }
    final position = _scroll.position;
    if (position.pixels - position.minScrollExtent > _olderEdge) return;
    final sync = ref.read(chatSyncProvider);
    if (sync == null) return;
    setState(() => _loadingOlder = true);
    _changedWhileLoading = false;
    var more = true;
    var failed = false;
    try {
      more = await sync.loadOlder(widget.conversation);
    } on AppFailure {
      failed = true;
    }
    if (!mounted) return;
    setState(() {
      _loadingOlder = false;
      _hasOlder = more;
      _olderFailed = failed;
    });
    if (more && !failed && !_changedWhileLoading) {
      _awaitingPage = true;
    } else {
      _afterFrame(_maybeLoadOlder);
    }
  }

  void _onEntries(AsyncValue<List<ChatEntry>> next) {
    final entries = next.value;
    if (entries == null) return;
    final wasAtBottom = _isAtBottom;
    var arrived = false;
    var sentByMe = false;
    if (_anchor == null) {
      // The first sent messages shown are history, wherever they came from.
      for (final e in entries.reversed) {
        if (e is SentEntry) {
          _anchor = e.message.id;
          break;
        }
      }
    }
    for (final e in entries) {
      final key = _keyOf(e);
      if (!_seen.add(key) || !_shownSome) continue;
      // Older pages land above the anchor and are history.
      if (!_isBelow(e)) continue;
      arrived = true;
      if (e is UnsentEntry) sentByMe = true;
      // What the opening catches up on is no live arrival.
      if (!_opening && _isRecent(e)) _live.add(key);
    }
    if (entries.isNotEmpty) _shownSome = true;
    final newest = entries.whereType<SentEntry>().lastOrNull?.message.id;
    final newestChanged = newest != _newestSent;
    _newestSent = newest;
    setState(() {
      _loaded = true;
      _entries = entries;
    });
    if (_loadingOlder) _changedWhileLoading = true;
    if (_awaitingPage) {
      _awaitingPage = false;
      _afterFrame(_maybeLoadOlder);
    }

    if (!_jumpedToEnd && entries.isNotEmpty) {
      _jumpedToEnd = true;
      _afterFrame(() => _toBottom(animate: false));
    } else if (arrived && (wasAtBottom || sentByMe)) {
      _afterFrame(() => _toBottom(animate: true));
    } else if (arrived) {
      _holdRead = true;
      _afterFrame(() => setState(() => _newBelow = true));
    } else if (wasAtBottom) {
      // Lines below may have grown; stay at the end.
      _afterFrame(() => _toBottom(animate: false));
    }
    if (newestChanged) _markRead();
  }

  /// Made a moment ago: what the app catches up on later is not delivered
  /// with the animation (spec 6.5).
  bool _isRecent(ChatEntry e) {
    final created = switch (e) {
      SentEntry(:final message) => message.createdAt,
      UnsentEntry(:final item) => item.createdAt,
    };
    return ref.read(clockProvider)().difference(created) <= _liveWindow;
  }

  /// Newer than the anchor: grows downwards.
  bool _isBelow(ChatEntry e) {
    final anchor = _anchor;
    return switch (e) {
      SentEntry(:final message) =>
        anchor == null || message.id.compareTo(anchor) > 0,
      UnsentEntry() => true,
    };
  }

  // --- scrolling ----------------------------------------------------------

  double get _toEnd {
    if (!_scroll.hasClients) return 0;
    final p = _scroll.position;
    return p.maxScrollExtent - p.pixels;
  }

  bool get _isAtBottom => !_scroll.hasClients || _toEnd <= _bottomEdge;

  void _onScroll() {
    if (_newBelow && _isAtBottom) {
      setState(() => _newBelow = false);
    }
    if (_holdRead && _isAtBottom) {
      _holdRead = false;
      _markRead();
    }
    unawaited(_maybeLoadOlder());
  }

  bool _onUserScroll(UserScrollNotification n) {
    if (_olderFailed) {
      _olderFailed = false;
      unawaited(_maybeLoadOlder());
    }
    return false;
  }

  void _toBottom({required bool animate}) {
    if (!mounted || !_scroll.hasClients) return;
    final target = _scroll.position.maxScrollExtent;
    if (!animate || MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(target);
      return;
    }
    unawaited(
      _scroll
          .animateTo(
            target,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          )
          .then((_) {
            // Lines laid out on the way may have made it longer.
            if (mounted && _scroll.hasClients && _toEnd > 0) {
              _scroll.jumpTo(_scroll.position.maxScrollExtent);
            }
          }),
    );
  }

  void _afterFrame(VoidCallback f) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) f();
      });

  // --- building -----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (!_loaded) return const SizedBox.expand();
    if (_entries.isEmpty) {
      return _Empty(
        opening: _opening,
        failure: _openFailure,
        onRetry: _retryOpen,
      );
    }

    final (above, below) = _rows(_entries);
    final l = AppLocalizations.of(context);
    return Stack(
      children: [
        NotificationListener<UserScrollNotification>(
          onNotification: _onUserScroll,
          child: CustomScrollView(
            controller: _scroll,
            center: _center,
            anchor: 1,
            slivers: [
              if (_loadingOlder)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Center(
                      child: SizedBox.square(
                        dimension: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  ),
                ),
              // Grows upwards: index 0 is the newest of these.
              _sliver(above.reversed.toList()),
              _sliver(below, key: _center),
            ],
          ),
        ),
        if (_newBelow)
          PositionedDirectional(
            start: 0,
            end: 0,
            bottom: 12,
            child: Center(
              child: FilledButton.tonalIcon(
                style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: () => _toBottom(animate: true),
                icon: const Icon(Icons.arrow_downward),
                label: Text(l.chat_new_messages),
              ),
            ),
          ),
      ],
    );
  }

  Widget _sliver(List<_Row> rows, {Key? key}) {
    final index = {for (final (i, r) in rows.indexed) r.key: i};
    return SliverPadding(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, i) => _build(context, rows[i]),
          childCount: rows.length,
          findChildIndexCallback: (key) => index[key],
        ),
      ),
    );
  }

  Widget _build(BuildContext context, _Row row) => switch (row) {
    _DayRow(:final day) => _DaySeparator(key: row.key, day: day),
    _EntryRow(:final entry, :final id) => Padding(
      key: row.key,
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: widget.itemBuilder(context, entry, deliver: _takeLive(id)),
    ),
  };

  /// Live only on the first build: a line built again after scrolling away
  /// does not play again.
  bool _takeLive(String id) {
    if (!_live.contains(id)) return false;
    _afterFrame(() => _live.remove(id));
    return true;
  }

  /// The lines above and below the anchor, each with its date separators.
  (List<_Row>, List<_Row>) _rows(List<ChatEntry> entries) {
    final above = <_Row>[];
    final below = <_Row>[];
    DateTime? lastDay;
    for (final e in entries) {
      final rows = _isBelow(e) ? below : above;
      final day = _dayOf(e);
      if (day != lastDay) {
        rows.add(_DayRow(day));
        lastDay = day;
      }
      rows.add(_EntryRow(e, _keyOf(e)));
    }
    return (above, below);
  }
}

/// Stays the same when an unsent item becomes its sent message.
String _keyOf(ChatEntry e) => switch (e) {
  SentEntry(:final message) => message.clientMsgId ?? message.id,
  UnsentEntry(:final item) => item.clientMsgId,
};

DateTime _dayOf(ChatEntry e) {
  final at = switch (e) {
    SentEntry(:final message) => message.createdAt,
    UnsentEntry(:final item) => item.createdAt,
  }.toLocal();
  return DateTime(at.year, at.month, at.day);
}

sealed class _Row {
  const new();

  Key get key;
}

final class _DayRow extends _Row {
  const new(this.day);

  final DateTime day;

  @override
  Key get key => ValueKey('day:$day');
}

final class _EntryRow extends _Row {
  const new(this.entry, this.id);

  final ChatEntry entry;
  final String id;

  @override
  Key get key => ValueKey('entry:$id');
}

class _DaySeparator extends StatelessWidget {
  const new({required this.day, super.key});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    final tag = locale.toString();
    final text = DateFormat.yMMMd(
      DateFormat.localeExists(tag) ? tag : locale.languageCode,
    ).format(day);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: Semantics(
          header: true,
          child: Text(
            text,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

/// Nothing to show: still opening, the opening failed, or no messages.
class _Empty extends StatelessWidget {
  const new({
    required this.opening,
    required this.failure,
    required this.onRetry,
  });

  final bool opening;
  final AppFailure? failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (opening) return const Center(child: CircularProgressIndicator());
    final failure = this.failure;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              failure == null ? l.chat_no_messages : localizedError(l, failure),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (failure != null) ...[
              const SizedBox(height: 8),
              TextButton(onPressed: onRetry, child: Text(l.common_retry)),
            ],
          ],
        ),
      ),
    );
  }
}
