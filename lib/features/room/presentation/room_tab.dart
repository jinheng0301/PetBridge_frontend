import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/chat/application/unread.dart';
import 'package:petbridge/features/push/presentation/push_prompt.dart';
import 'package:petbridge/features/room/application/checkin_controller.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/room_admin.dart';
import 'package:petbridge/features/room/application/room_view.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';
import 'package:petbridge/features/room/presentation/celebration_host.dart';
import 'package:petbridge/features/room/presentation/checkin_clock.dart';
import 'package:petbridge/features/room/presentation/energy_row.dart';
import 'package:petbridge/features/room/presentation/member_sheet.dart';
import 'package:petbridge/features/room/presentation/room_backdrop.dart';
import 'package:petbridge/features/room/presentation/room_member_name.dart';
import 'package:petbridge/features/room/presentation/room_scene.dart';
import 'package:petbridge/features/room/presentation/room_title.dart';
import 'package:petbridge/features/room/presentation/room_top_bar.dart';
import 'package:petbridge/features/room/presentation/rooms_load_failed.dart';
import 'package:petbridge/features/room/presentation/solo_actions.dart';
import 'package:petbridge/features/room/presentation/switch_room.dart';
import 'package:petbridge/features/safety/application/blocks.dart';
import 'package:petbridge/features/safety/presentation/person_sheet.dart';
import 'package:petbridge/features/safety/presentation/safety_actions.dart';

/// The room tab: the selected room drawn live with its pets, a top bar to
/// switch rooms, and while the user is alone a card pointing to the join
/// page and the backpack. Not a list, so no pull-down refresh; the rooms
/// reload on app resume and on member changes (realtime coordinator).
class RoomTab extends ConsumerWidget {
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
      // Every onboarded user has a room; this only shows if the list is
      // somehow empty.
      body = const Column(
        children: [
          Expanded(child: RoomBackdrop()),
          _SoloCard(),
        ],
      );
    } else {
      body = _Room(rooms: rooms.requireValue, room: selected);
    }
    return Scaffold(
      // People who were already in someone's room before pushes existed
      // are asked here once (design 6.3).
      body: AskForPushWhen(
        when: ref.watch(roomModeProvider) == RoomMode.inRoom,
        child: body,
      ),
    );
  }
}

class _Room extends ConsumerWidget {
  const new({required this.rooms, required this.room});

  final List<Room> rooms;
  final Room room;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final view = ref.watch(roomViewProvider(room.id));
    // Watched, never kept: the coordinator is rebuilt per session.
    final coordinator = ref.watch(realtimeCoordinatorProvider);
    final reconnecting = ref.watch(wsReconnectingProvider);
    final solo = ref.watch(roomModeProvider) == RoomMode.solo;
    final meId = ref.watch(readyUserIdProvider) ?? '';
    if (view == null) return const Center(child: CircularProgressIndicator());
    final now = ref.watch(checkinNowProvider(room.id));
    final progress = view.progress;
    final mine = view.members.where((m) => m.userId == meId).firstOrNull;

    void goToBag() => context.go(Routes.homeBag);

    Future<void> checkIn() async {
      try {
        await ref.read(checkinControllerProvider(room.id).notifier).checkIn();
      } on AppFailure catch (e) {
        if (context.mounted) showRoomFailure(context, e);
      }
    }

    Widget sceneFor(CelebrationView celebration) => Stack(
      children: [
        Positioned.fill(
          child: RoomScene(
            // A fresh scene per room: no cute counts carried across.
            key: ValueKey(room.id),
            view: view,
            meId: meId,
            actions: coordinator.petActions(room.id),
            onTapPet: (userId) =>
                ref.read(realtimeCoordinatorProvider).tapPet(room.id, userId),
            onLongPressPet: (userId) =>
                _openMemberSheet(context, ref, view, userId),
            // The card already offers the invite while the user is alone.
            onInvite: view.isOwner && !solo ? goToBag : null,
            now: now,
            selfHopTick: celebration.selfHopTick,
            confettiTick: celebration.confettiTick,
            hiddenDecor: celebration.hiddenDecor,
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 9, 12, 0),
                  child: RoomTopBar(
                    title: roomTitle(l, room),
                    memberCount: view.memberCount,
                    capacity: view.capacity,
                    canSwitch: rooms.length > 1,
                    onSwitch: () => switchToNextRoom(ref, rooms, room),
                    dot: ref.watch(otherRoomUnreadProvider(room.id)),
                    menu: _RoomMenu(roomId: room.id, isOwner: view.isOwner),
                  ),
                ),
                if (progress != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
                    child: EnergyRow(
                      progress: progress,
                      checkedIn: isCheckedIn(mine?.checkinExpiresAt, now),
                      busy: ref.watch(checkinControllerProvider(room.id)),
                      onCheckIn: () => unawaited(checkIn()),
                      onOpenDecor: () =>
                          unawaited(context.push(Routes.decorPath(room.id))),
                    ),
                  ),
                if (reconnecting) ...[
                  const SizedBox(height: 6),
                  const _ReconnectingPill(),
                ],
              ],
            ),
          ),
        ),
      ],
    );

    final scene = _OnScreen(
      // A fresh host per room: no card follows the user to another room.
      key: ValueKey('celebrations-${room.id}'),
      builder: (visible) => CelebrationHost(
        celebrations: coordinator.celebrations(room.id),
        visible: visible,
        builder: (_, celebration) => sceneFor(celebration),
      ),
    );

    if (!solo) return scene;
    return Column(
      children: [
        Expanded(child: scene),
        const _SoloCard(),
      ],
    );
  }

  /// Long press on another member's pet in the user's own room.
  Future<void> _openMemberSheet(
    BuildContext context,
    WidgetRef ref,
    RoomView view,
    String userId,
  ) async {
    final meId = ref.read(readyUserIdProvider);
    final member = view.members.where((m) => m.userId == userId).firstOrNull;
    if (member == null || userId == meId) return;
    final l = AppLocalizations.of(context);
    final action = await showPersonSheet(
      context,
      title: memberSheetTitle(l, member),
      blocked: ref.read(isBlockedProvider(userId)),
    );
    if (action == null || !context.mounted) return;
    await runPersonAction(
      context,
      ref,
      action,
      roomId: view.roomId,
      userId: userId,
      name: memberDisplayName(l, member),
      petType: member.petType,
    );
  }
}

enum _MenuAction { manage, leave }

/// The `⋯` button: manage in the user's own room, leave in a friend's.
class _RoomMenu extends ConsumerStatefulWidget {
  const new({required this.roomId, required this.isOwner});

  final String roomId;
  final bool isOwner;

  @override
  ConsumerState<_RoomMenu> createState() => _RoomMenuState();
}

class _RoomMenuState extends ConsumerState<_RoomMenu> {
  bool _busy = false;

  Future<void> _leave() async {
    final l = AppLocalizations.of(context);
    final ok = await confirmAction(
      context,
      title: l.room_leave_confirm_title,
      body: l.room_leave_confirm_body,
      confirmLabel: l.room_leave,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(roomAdminProvider).leave(widget.roomId);
    } on AppFailure catch (e) {
      if (mounted) showRoomFailure(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PopupMenuButton<_MenuAction>(
      key: const Key('room-menu'),
      enabled: !_busy,
      padding: EdgeInsets.zero,
      icon: const DecoratedBox(
        decoration: BoxDecoration(
          color: Color(0xE6FFFFFF),
          shape: BoxShape.circle,
        ),
        child: SizedBox.square(
          dimension: 32,
          child: Icon(Icons.more_horiz, size: 20, color: Color(0xFF3A2E2E)),
        ),
      ),
      onSelected: (action) {
        switch (action) {
          case _MenuAction.manage:
            unawaited(context.push(Routes.roomManagePath(widget.roomId)));
          case _MenuAction.leave:
            unawaited(_leave());
        }
      },
      itemBuilder: (_) => [
        if (widget.isOwner)
          PopupMenuItem(value: _MenuAction.manage, child: Text(l.manage_open))
        else
          PopupMenuItem(
            value: _MenuAction.leave,
            child: Text(
              l.room_leave,
              style: const TextStyle(color: roomDanger),
            ),
          ),
      ],
    );
  }
}

/// Whether the room is really on screen: its tab is the active branch and
/// nothing opaque is pushed over it (both turn tickers off), and the app is
/// resumed.
class _OnScreen extends StatefulWidget {
  const new({required this.builder, super.key});

  final Widget Function(bool visible) builder;

  @override
  State<_OnScreen> createState() => _OnScreenState();
}

class _OnScreenState extends State<_OnScreen> {
  late final AppLifecycleListener _lifecycle;
  bool _resumed = true;

  @override
  void initState() {
    super.initState();
    final now = WidgetsBinding.instance.lifecycleState;
    _resumed = now == null || now == AppLifecycleState.resumed;
    _lifecycle = AppLifecycleListener(
      onStateChange: (s) =>
          setState(() => _resumed = s == AppLifecycleState.resumed),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(_resumed && TickerMode.valuesOf(context).enabled);
}

class _ReconnectingPill extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const Key('room-reconnecting'),
      decoration: const ShapeDecoration(
        color: Color(0xFFFFF4C2),
        shape: StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          AppLocalizations.of(context).room_reconnecting,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: const Color(0xFF7A5B00)),
        ),
      ),
    );
  }
}

/// Under the scene while the user is alone: enter a friend's code, or
/// invite friends from the backpack.
class _SoloCard extends StatelessWidget {
  const new();

  /// The floor colour, so the card sits on the room's floor.
  static const _floor = Color(0xFFE2B582);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ColoredBox(
      color: _floor,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          child: Card(
            key: const Key('room-solo-card'),
            margin: EdgeInsets.zero,
            color: const Color(0xF2FFFFFF),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.room_solo_card),
                  const SizedBox(height: 10),
                  const SoloActions(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
