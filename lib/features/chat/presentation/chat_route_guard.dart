import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/chat/application/conversation_list.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/room_live.dart';
import 'package:petbridge/features/room/application/room_view.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';
import 'package:petbridge/features/room/presentation/rooms_load_failed.dart';

/// Guards a chat page. The session redirect cannot see rooms, so the page
/// checks itself: while the rooms load a spinner; a failed first load shows
/// the retry (not "room is gone"); a room that is not listed, a minor in a
/// direct message, or a conversation with oneself goes back to `/home/chat`.
///
/// [peerId] makes it a direct-message page; the [builder] then gets the peer
/// as a live member, `null` once they have left the room.
class ChatRouteGuard extends ConsumerStatefulWidget {
  const new({
    required this.roomId,
    required this.builder,
    super.key,
    this.peerId,
  });

  final String roomId;
  final String? peerId;
  final Widget Function(BuildContext context, Room room, LiveMember? peer)
  builder;

  @override
  ConsumerState<ChatRouteGuard> createState() => _ChatRouteGuardState();
}

class _ChatRouteGuardState extends ConsumerState<ChatRouteGuard> {
  bool _leaving = false;

  void _leave() {
    if (_leaving) return;
    _leaving = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(Routes.homeChat);
    });
  }

  @override
  Widget build(BuildContext context) {
    final rooms = ref.watch(roomsProvider);
    final room = rooms.value?.where((r) => r.id == widget.roomId).firstOrNull;
    final peerId = widget.peerId;
    final meId = ref.watch(readyUserIdProvider);
    final dmAllowed = ref.watch(dmAllowedProvider);
    final view = ref.watch(roomViewProvider(widget.roomId));

    if (!rooms.hasValue) {
      return Scaffold(
        body: rooms.hasError
            ? RoomsLoadFailed(failure: AppFailure.from(rooms.error!))
            : const Center(child: CircularProgressIndicator()),
      );
    }
    if (room == null || (peerId != null && (!dmAllowed || peerId == meId))) {
      _leave();
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final peer = view?.members.where((m) => m.userId == peerId).firstOrNull;
    return widget.builder(context, room, peer);
  }
}
