import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/chat/application/unread.dart';
import 'package:petbridge/features/home/presentation/exit_dialog.dart';
import 'package:petbridge/features/invite/application/codes_provider.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/features/safety/application/blocks.dart';

/// Bottom navigation for the four home tabs: room, chat, backpack, me.
/// Also reloads the codes whenever the app comes back to the foreground;
/// the rooms are reloaded by the realtime coordinator. Tells the user when
/// they were moved out of a room, and closes that room's page if they are on
/// one; the only place that does. Back on any of the four tabs asks before
/// leaving the app; Back on a page opened above a tab still just closes it.
class HomeShell extends ConsumerStatefulWidget {
  const new({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  late final AppLifecycleListener _lifecycle;
  StreamSubscription<KickNotice>? _kicks;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
    // The coordinator is rebuilt per session: follow the current one.
    ref.listenManual(
      realtimeCoordinatorProvider,
      (_, coordinator) => _followKicks(coordinator),
      fireImmediately: true,
    );
  }

  void _followKicks(RealtimeCoordinator coordinator) {
    unawaited(_kicks?.cancel());
    _kicks = coordinator.kicks.listen(_onKick);
  }

  void _onKick(KickNotice notice) {
    if (!mounted || notice.reason == KickReason.left) return;
    // A page of that room is closed. The snack bar is the root messenger's,
    // so it stays on screen across the navigation.
    final router = GoRouter.of(context);
    if (router.state.uri.path.startsWith('/room/${notice.roomId}/')) {
      router.go(Routes.homeChat);
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).room_left_notice)),
      );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_kicks?.cancel());
    super.dispose();
  }

  void _onResume() {
    unawaited(_refreshCodes());
    ref.read(blocksProvider.notifier).reloadIfFailed();
  }

  Future<void> _refreshCodes() async {
    try {
      await ref.read(codesProvider.notifier).refresh();
    } on AppFailure {
      // Keep what is shown; the next resume or pull-down tries again.
    }
  }

  bool _askingExit = false;

  Future<void> _confirmExit() async {
    // A second Back while the dialog is open closes the dialog itself; this
    // only guards against a double fire.
    if (_askingExit) return;
    _askingExit = true;
    final session = ref.read(sessionControllerProvider);
    final pet = session is SessionReady ? session.me.petType : null;
    final ok = await showExitDialog(context, petType: pet);
    _askingExit = false;
    if (ok) await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    final l = AppLocalizations.of(context);
    final unread = ref.watch(unreadTotalProvider);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_confirmExit());
      },
      child: Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) =>
              shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home),
              label: l.home_tab_room,
            ),
            NavigationDestination(
              icon: Badge(
                key: const Key('chat-tab-unread'),
                isLabelVisible: unread > 0,
                label: Text(unreadLabel(unread)),
                child: const Icon(Icons.chat_bubble),
              ),
              label: l.home_tab_chat,
            ),
            NavigationDestination(
              icon: const Icon(Icons.backpack),
              label: l.home_tab_bag,
            ),
            NavigationDestination(
              icon: const Icon(Icons.person),
              label: l.home_tab_me,
            ),
          ],
        ),
      ),
    );
  }
}
