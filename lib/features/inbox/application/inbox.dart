import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/features/chat/application/reactions.dart';
import 'package:petbridge/features/inbox/data/inbox_repository.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';

/// One item of the inbox (notice replies spec 5.5, 5.6).
@immutable
class InboxEntry {
  const new({
    required this.id,
    required this.kind,
    required this.actorCount,
    required this.updatedAt,
    required this.read,
    this.roomId,
    this.roomOwnerNickname,
    this.actorName,
    this.actorPet,
    this.noticeId,
    this.excerpt,
  });

  final String id;

  /// The server's kind, e.g. `notice_reply`.
  final String kind;
  final String? roomId;

  /// The app names a room after its owner.
  final String? roomOwnerNickname;
  final String? actorName;
  final String? actorPet;

  /// For `notice_reaction`, how many people; else 1.
  final int actorCount;

  /// The notice to open.
  final String? noticeId;

  /// The notice's or reply's text as the user reads it, short.
  final String? excerpt;
  final DateTime updatedAt;
  final bool read;

  InboxEntry copyWith({bool? read}) => InboxEntry(
    id: id,
    kind: kind,
    roomId: roomId,
    roomOwnerNickname: roomOwnerNickname,
    actorName: actorName,
    actorPet: actorPet,
    actorCount: actorCount,
    noticeId: noticeId,
    excerpt: excerpt,
    updatedAt: updatedAt,
    read: read ?? this.read,
  );
}

/// Whether the bell shows its dot: asked at start and on resume, set by
/// `inbox.new`.
final inboxUnreadProvider = NotifierProvider<InboxUnread, bool>(
  InboxUnread.new,
);

class InboxUnread extends Notifier<bool> {
  @override
  bool build() {
    if (ref.watch(readyUserIdProvider) == null) return false;
    final sub = ref.watch(realtimeFramesProvider).listen((f) {
      if (f.t == 'inbox.new') state = true;
    });
    final lifecycle = AppLifecycleListener(
      onResume: () => unawaited(refresh()),
    );
    ref.onDispose(() {
      unawaited(sub.cancel());
      lifecycle.dispose();
    });
    unawaited(refresh());
    return false;
  }

  /// Asks the server. A failure keeps what is shown.
  Future<void> refresh() async {
    try {
      final unread = await ref.read(inboxRepositoryProvider).hasUnread();
      if (ref.mounted) state = unread;
    } on Object {
      // Shown again on the next event or resume.
    }
  }
}

/// The inbox list while its page is open; newest first.
final AsyncNotifierProvider<InboxController, List<InboxEntry>> inboxProvider =
    AsyncNotifierProvider.autoDispose<InboxController, List<InboxEntry>>(
      InboxController.new,
    );

class InboxController extends AsyncNotifier<List<InboxEntry>> {
  bool _hasMore = false;

  /// Whether [loadMore] has anything to load.
  bool get hasMore => _hasMore;

  @override
  Future<List<InboxEntry>> build() async {
    final sub = ref.watch(realtimeFramesProvider).listen((f) {
      if (f.t == 'inbox.new') unawaited(_reload());
    });
    ref.onDispose(sub.cancel);
    final page = await ref.read(inboxRepositoryProvider).list();
    _hasMore = page.hasMore;
    return page.items;
  }

  Future<void> _reload() async {
    final page = await ref.read(inboxRepositoryProvider).list();
    if (!ref.mounted) return;
    _hasMore = page.hasMore;
    state = AsyncData(page.items);
  }

  Future<void> loadMore() async {
    final items = state.value;
    if (!_hasMore || items == null || items.isEmpty) return;
    final page = await ref
        .read(inboxRepositoryProvider)
        .list(before: items.last.id);
    if (!ref.mounted) return;
    _hasMore = page.hasMore;
    state = AsyncData([...items, ...page.items]);
  }

  Future<void> markRead(String id) async {
    _set((e) => e.id == id);
    await ref.read(inboxRepositoryProvider).markRead(id);
    await ref.read(inboxUnreadProvider.notifier).refresh();
  }

  Future<void> markAllRead() async {
    _set((_) => true);
    await ref.read(inboxRepositoryProvider).markAllRead();
    await ref.read(inboxUnreadProvider.notifier).refresh();
  }

  void _set(bool Function(InboxEntry) which) {
    final items = state.value;
    if (items == null) return;
    state = AsyncData([
      for (final e in items)
        if (which(e)) e.copyWith(read: true) else e,
    ]);
  }
}
