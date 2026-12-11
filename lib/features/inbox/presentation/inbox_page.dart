import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/inbox/application/inbox.dart';
import 'package:petbridge/features/pet/presentation/pet_view.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';
import 'package:petbridge/features/room/presentation/room_title.dart';

/// Everything the user was told about, except direct messages, newest first
/// (notice replies spec 5.7). Unread rows are tinted and dotted.
class InboxPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final inbox = ref.watch(inboxProvider);
    final rooms = ref.watch(roomsProvider).value ?? const <Room>[];
    return Scaffold(
      appBar: AppBar(
        title: Text(l.inbox_title),
        actions: [
          TextButton(
            onPressed: () => unawaited(
              ref.read(inboxProvider.notifier).markAllRead().catchError((_) {}),
            ),
            child: Text(l.inbox_read_all),
          ),
        ],
      ),
      body: switch (inbox) {
        AsyncData(:final value) when value.isEmpty => Center(
          child: Text(l.inbox_empty),
        ),
        AsyncData(:final value) => NotificationListener<ScrollEndNotification>(
          onNotification: (n) {
            if (n.metrics.extentAfter < 200) {
              unawaited(
                ref.read(inboxProvider.notifier).loadMore().catchError((_) {}),
              );
            }
            return false;
          },
          child: ListView.separated(
            itemCount: value.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) => _Row(entry: value[i], rooms: rooms),
          ),
        ),
        AsyncError() => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(inboxProvider),
            child: Text(l.inbox_title),
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Row extends ConsumerWidget {
  const new({required this.entry, required this.rooms});

  final InboxEntry entry;
  final List<Room> rooms;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final room = rooms.where((r) => r.id == entry.roomId).firstOrNull;
    final roomName = room != null
        ? roomTitle(l, room)
        : ownerRoomTitle(l, entry.roomOwnerNickname);
    final excerpt = entry.excerpt;
    return Material(
      key: ValueKey('inbox-row-${entry.id}'),
      color: entry.read
          ? Colors.transparent
          : scheme.primaryContainer.withValues(alpha: 0.35),
      child: InkWell(
        onTap: () => _open(context, ref, room),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PetView(petType: entry.actorPet ?? '', size: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inboxText(l, entry),
                      style: theme.textTheme.bodyMedium,
                    ),
                    if (excerpt != null && excerpt.isNotEmpty)
                      Text(
                        excerpt,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    const SizedBox(height: 2),
                    Text(
                      '$roomName · ${_when(entry.updatedAt)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (!entry.read)
                Container(
                  key: ValueKey('inbox-dot-${entry.id}'),
                  margin: const EdgeInsets.only(left: 8, top: 6),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: scheme.error,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static String _when(DateTime t) {
    final local = t.toLocal();
    final now = DateTime.now();
    final today =
        local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
    return today
        ? DateFormat.Hm().format(local)
        : DateFormat.Md().format(local);
  }

  /// Marks it read, then goes where its kind says (spec 5.7).
  void _open(BuildContext context, WidgetRef ref, Room? room) {
    unawaited(
      ref.read(inboxProvider.notifier).markRead(entry.id).catchError((_) {}),
    );
    final roomId = entry.roomId;
    final notice = entry.noticeId;
    switch (entry.kind) {
      case 'notice_new' || 'notice_reaction' || 'notice_reply':
        if (room == null || roomId == null || notice == null) {
          _gone(context);
          return;
        }
        unawaited(
          context.push(
            entry.kind == 'notice_reply'
                ? Routes.noticeRepliesPath(roomId, notice)
                : Routes.noticePath(roomId),
          ),
        );
      case 'member_joined' ||
          'checkin_nudge' ||
          'member_leaving' ||
          'member_returned':
        if (room == null) return;
        ref.read(selectedRoomIdProvider.notifier).select(room.id);
        context.go(Routes.home);
      default:
        // kicked, dissolved, code_void: nothing to open.
        break;
    }
  }

  void _gone(BuildContext context) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).chat_notice_gone)),
    );
}

/// What an inbox item says, in the user's language.
String inboxText(AppLocalizations l, InboxEntry e) {
  final name = (e.actorName == null || e.actorName!.isEmpty)
      ? l.chat_sender_deleted
      : e.actorName!;
  return switch (e.kind) {
    'notice_new' => l.inbox_notice_new(name),
    'notice_reply' => l.inbox_notice_reply(name),
    'notice_reaction' when e.actorCount > 1 => l.inbox_notice_reaction_many(
      name,
      e.actorCount,
      e.actorCount - 1,
    ),
    'notice_reaction' => l.inbox_notice_reaction(name),
    'member_joined' => l.inbox_member_joined(name),
    'kicked' => l.inbox_kicked,
    'dissolved' => l.inbox_dissolved,
    'code_void' => l.inbox_code_void,
    'checkin_nudge' => l.inbox_checkin_nudge(name),
    'member_leaving' => l.inbox_member_leaving(name),
    'member_returned' => l.inbox_member_returned(name),
    _ => l.inbox_title,
  };
}
