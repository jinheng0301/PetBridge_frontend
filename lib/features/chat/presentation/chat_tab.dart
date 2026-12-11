import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/application/conversation_list.dart';
import 'package:petbridge/features/chat/application/unread.dart';
import 'package:petbridge/features/inbox/presentation/inbox_bell.dart';
import 'package:petbridge/features/pet/presentation/pet_catalog.dart';
import 'package:petbridge/features/pet/presentation/pet_view.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/room_live.dart';
import 'package:petbridge/features/room/application/room_view.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';
import 'package:petbridge/features/room/presentation/room_member_name.dart';
import 'package:petbridge/features/room/presentation/room_title.dart';
import 'package:petbridge/features/room/presentation/room_top_bar.dart';
import 'package:petbridge/features/room/presentation/rooms_load_failed.dart';
import 'package:petbridge/features/room/presentation/solo_actions.dart';
import 'package:petbridge/features/room/presentation/switch_room.dart';
import 'package:petbridge/features/safety/application/blocks.dart';

/// The chat tab: the room notices and one conversation per other member of
/// the selected room (shared with the room tab).
class ChatTab extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rooms = ref.watch(roomsProvider);
    final selected = ref.watch(selectedRoomProvider);

    final Widget body;
    if (!rooms.hasValue && rooms.hasError) {
      body = RoomsLoadFailed(failure: AppFailure.from(rooms.error!));
    } else if (!rooms.hasValue) {
      body = const Center(child: CircularProgressIndicator());
    } else if (selected == null) {
      body = const SizedBox.shrink();
    } else {
      body = _Conversations(rooms: rooms.requireValue, room: selected);
    }
    return Scaffold(body: SafeArea(bottom: false, child: body));
  }
}

class _Conversations extends ConsumerWidget {
  const new({required this.rooms, required this.room});

  final List<Room> rooms;
  final Room room;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final view = ref.watch(roomViewProvider(room.id));
    final rows = ref.watch(conversationListProvider(room.id));
    final solo = room.isOwner && ref.watch(roomModeProvider) == RoomMode.solo;
    final now = ref.watch(clockProvider)();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 9, 4, 6),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: RoomTopBar(
                    title: roomTitle(l, room),
                    memberCount: view?.memberCount ?? room.memberCount,
                    capacity: view?.capacity ?? room.capacity,
                    canSwitch: rooms.length > 1,
                    onSwitch: () => switchToNextRoom(ref, rooms, room),
                    dot: ref.watch(otherRoomUnreadProvider(room.id)),
                  ),
                ),
              ),
              const InboxBell(),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            children: [
              for (final row in rows)
                _ConversationTile(
                  key: ValueKey(row.conversation),
                  row: row,
                  members: view?.members ?? const [],
                  now: now,
                ),
              if (solo) const _SoloBlock(),
            ],
          ),
        ),
      ],
    );
  }
}

class _ConversationTile extends ConsumerWidget {
  const new({
    required this.row,
    required this.members,
    required this.now,
    super.key,
  });

  final ConversationRow row;
  final List<LiveMember> members;
  final DateTime now;

  /// The conversation's name; the room notices have their own.
  String _name(AppLocalizations l) {
    final member = row.member;
    return member == null ? l.chat_notice_title : memberDisplayName(l, member);
  }

  String _preview(AppLocalizations l) {
    final last = row.last;
    if (last == null) return l.chat_no_messages;
    final text = previewText(last);
    if (last.mine) return l.chat_preview_mine(text);
    if (row.conversation is! NoticeConversation) return text;
    final nickname = last.senderNickname;
    final sender = nickname != null && nickname.isNotEmpty
        ? nickname
        : members
              .where((m) => m.userId == last.senderId)
              .map((m) => memberDisplayName(l, m))
              .firstOrNull;
    return l.chat_preview_from(sender ?? l.room_member_unknown, text);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final peer = row.member?.userId;
    final blocked =
        row.conversation is DmConversation &&
        peer != null &&
        ref.watch(isBlockedProvider(peer));
    final unread = blocked ? 0 : ref.watch(unreadProvider(row.conversation));
    final name = _name(l);
    final preview = blocked ? l.safety_blocked_preview : _preview(l);
    final last = row.last;
    final time = last == null ? null : _formatTime(context, last, now);

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: '$name. $preview',
      onTap: () => _open(context),
      child: InkWell(
        onTap: () => _open(context),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _Avatar(member: row.member),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
                      ),
                      Text(
                        preview,
                        key: Key('chat-preview-${row.conversation.key}'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (time != null || unread > 0) ...[
                  const SizedBox(width: 8),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (time != null)
                        Text(
                          time,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      if (unread > 0)
                        Badge(
                          key: Key('chat-unread-${row.conversation.key}'),
                          label: Text(unreadLabel(unread)),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context) {
    final path = switch (row.conversation) {
      DmConversation(:final roomId, :final peerId) => Routes.dmPath(
        roomId,
        peerId,
      ),
      NoticeConversation(:final roomId) ||
      ReplyConversation(:final roomId) => Routes.noticePath(roomId),
    };
    unawaited(context.push(path));
  }

  /// `HH:mm` for today, otherwise a short date in the UI language.
  static String _formatTime(
    BuildContext context,
    ChatMessage message,
    DateTime now,
  ) {
    final at = message.createdAt.toLocal();
    final today = DateTime(now.year, now.month, now.day);
    if (!at.isBefore(today) &&
        at.isBefore(today.add(const Duration(days: 1)))) {
      return DateFormat.Hm().format(at);
    }
    final locale = Localizations.localeOf(context);
    final tag = locale.toString();
    return DateFormat.Md(
      DateFormat.localeExists(tag) ? tag : locale.languageCode,
    ).format(at);
  }
}

class _Avatar extends StatelessWidget {
  const new({required this.member});

  /// `null` for the notices.
  final LiveMember? member;

  static const _size = 44.0;

  @override
  Widget build(BuildContext context) {
    final m = member;
    final petType = m?.petType;
    if (m != null && petType != null && isKnownPet(petType)) {
      return SizedBox.square(
        dimension: _size,
        child: PetView(
          petType: petType,
          size: _size,
          animate: false,
          pose: m.presence == Presence.offline ? PetPose.sleep : PetPose.idle,
        ),
      );
    }
    final scheme = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: _size / 2,
      backgroundColor: scheme.secondaryContainer,
      child: Icon(
        m == null ? Icons.campaign_outlined : Icons.pets,
        color: scheme.onSecondaryContainer,
      ),
    );
  }
}

/// Under the rows while the user is alone in their own room.
class _SoloBlock extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      key: const Key('chat-solo'),
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Column(
        children: [
          Text(l.chat_solo_body, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          const SoloActions(),
        ],
      ),
    );
  }
}
