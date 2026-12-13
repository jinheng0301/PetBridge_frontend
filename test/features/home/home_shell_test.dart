import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/app/app.dart';
import 'package:petbridge/app/router/app_router.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/storage/prefs_store.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/auth/presentation/login_page.dart';
import 'package:petbridge/features/chat/application/unread.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';
import 'package:petbridge/features/chat/presentation/chat_tab.dart';
import 'package:petbridge/features/chat/presentation/notice_page.dart';
import 'package:petbridge/features/home/presentation/exit_dialog.dart';
import 'package:petbridge/features/home/presentation/home_shell.dart';
import 'package:petbridge/features/home/presentation/me_tab.dart';
import 'package:petbridge/features/invite/data/invite_repository.dart';
import 'package:petbridge/features/pet/presentation/pet_view.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/data/room_repository.dart';
import 'package:petbridge/features/safety/application/blocks.dart';
import 'package:petbridge/features/safety/data/safety_repository.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/widget_overrides.dart';

void main() {
  late FakeSessionController session;
  late MockRoomRepository rooms;
  late MockInviteRepository invites;

  const me = Me(
    id: 'u1',
    onboarded: true,
    nickname: 'Aki',
    mbti: 'ENFP',
    petType: 'happy_shiba',
  );

  late StreamController<KickNotice> kicks;

  setUp(() => kicks = StreamController<KickNotice>.broadcast());
  tearDown(() => kicks.close());

  Future<void> pumpHome(
    WidgetTester tester, {
    bool fakeKicks = false,
    List<Room> listed = const [],
    List<Override> overrides = const [],
  }) async {
    final coordinator = MockCoordinator();
    when(() => coordinator.kicks).thenAnswer((_) => kicks.stream);
    when(() => coordinator.petActions(any()))
        .thenAnswer((_) => const Stream.empty());
    when(() => coordinator.celebrations(any()))
        .thenAnswer((_) => const Stream.empty());
    when(() => coordinator.chatSignals).thenAnswer((_) => const Stream.empty());
    when(() => coordinator.liveEvents).thenAnswer((_) => const Stream.empty());
    session = FakeSessionController(const SessionReady(me));
    rooms = MockRoomRepository();
    when(() => rooms.listMine()).thenAnswer((_) async => listed);
    invites = MockInviteRepository();
    when(() => invites.listCodes()).thenAnswer((_) async => []);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionControllerProvider.overrideWith(() => session),
          prefsStoreProvider.overrideWithValue(stubPrefs()),
          roomRepositoryProvider.overrideWithValue(rooms),
          inviteRepositoryProvider.overrideWithValue(invites),
          // No real socket in widget tests.
          wsClientProvider.overrideWithValue(null),
          // Nor a database.
          chatStoreProvider.overrideWithValue(null),
          ...widgetOverrides(),
          ...overrides,
          if (fakeKicks)
            realtimeCoordinatorProvider.overrideWithValue(coordinator),
        ],
        child: const PetBridgeApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows four tabs in order', (tester) async {
    await pumpHome(tester);

    final labels = tester
        .widgetList<NavigationDestination>(find.byType(NavigationDestination))
        .map((d) => d.label)
        .toList();
    expect(labels, [
      en.home_tab_room,
      en.home_tab_chat,
      en.home_tab_bag,
      en.home_tab_me,
    ]);
  });

  testWidgets('chat tab shows the conversation list', (tester) async {
    await pumpHome(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(en.home_tab_chat),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ChatTab), findsOneWidget);
  });

  testWidgets('me tab shows nickname, MBTI and pet', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.text(en.home_tab_me).last);
    await tester.pumpAndSettle();

    expect(find.byType(MeTab), findsOneWidget);
    expect(find.text('Aki'), findsOneWidget);
    expect(find.byType(PetView), findsOneWidget);
    // The drawn pet has no text; MBTI and pet name are chips on the card.
    expect(find.text('ENFP'), findsOneWidget);
    expect(find.text(en.pet_happy_shiba_name), findsOneWidget);
  });

  testWidgets('logout returns to login', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.text(en.home_tab_me).last);
    await tester.pumpAndSettle();
    // Logging out lives in settings, behind the gear.
    await tester.tap(find.byTooltip(en.settings_title));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text(en.common_logout));
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.common_logout));
    await tester.pumpAndSettle();
    // Settings ask before logging out.
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(en.common_logout),
      ),
    );
    await tester.pumpAndSettle();

    expect(session.calls, ['logout']);
    expect(find.byType(LoginPage), findsOneWidget);
  });

  group('Back on a home tab', () {
    late List<String> platformCalls;

    setUp(() {
      platformCalls = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            platformCalls.add(call.method);
            return null;
          });
    });
    tearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );

    for (final (i, tab) in const ['room', 'chat', 'bag', 'me'].indexed) {
      testWidgets('on the $tab tab asks with the pet before leaving', (
        tester,
      ) async {
        await pumpHome(tester);
        final labels = [
          en.home_tab_room,
          en.home_tab_chat,
          en.home_tab_bag,
          en.home_tab_me,
        ];
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text(labels[i]),
          ),
        );
        await tester.pumpAndSettle();

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(find.byType(ExitDialog), findsOneWidget);
        expect(find.text(en.home_exit_title), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(ExitDialog),
            matching: find.byType(PetView),
          ),
          findsOneWidget,
        );
        expect(platformCalls, isNot(contains('SystemNavigator.pop')));
      });
    }

    testWidgets('stay keeps the app open on the same tab', (tester) async {
      await pumpHome(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('exit-dialog-stay')));
      await tester.pumpAndSettle();

      expect(find.byType(ExitDialog), findsNothing);
      expect(find.byType(HomeShell), findsOneWidget);
      expect(platformCalls, isNot(contains('SystemNavigator.pop')));
    });

    testWidgets('see you soon leaves the app', (tester) async {
      await pumpHome(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('exit-dialog-leave')));
      await tester.pumpAndSettle();

      expect(platformCalls, contains('SystemNavigator.pop'));
    });

    testWidgets('on a page above a tab just closes the page', (tester) async {
      await pumpHome(tester);
      await tester.tap(find.text(en.home_tab_me).last);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(en.settings_title));
      await tester.pumpAndSettle();
      expect(find.byType(MeTab), findsNothing);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(ExitDialog), findsNothing);
      expect(find.byType(MeTab), findsOneWidget);
    });
  });

  testWidgets('refreshes rooms on resume', (tester) async {
    await pumpHome(tester);
    clearInteractions(rooms);

    const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pumpAndSettle();

    verify(() => rooms.listMine()).called(1);
  });

  testWidgets('reloads a block list that failed to load on resume', (
    tester,
  ) async {
    final safety = _FailingSafety();
    await pumpHome(
      tester,
      overrides: [safetyRepositoryProvider.overrideWithValue(safety)],
    );
    final c = ProviderScope.containerOf(tester.element(find.byType(HomeShell)))
      ..listen(blocksProvider, (_, _) {});
    await tester.pumpAndSettle();
    expect(c.read(blocksProvider).hasError, isTrue);

    safety.fail = false;
    const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pumpAndSettle();

    expect(c.read(isBlockedProvider('a')), isTrue);
  });

  testWidgets('refreshes codes on resume', (tester) async {
    await pumpHome(tester);
    clearInteractions(invites);

    const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pumpAndSettle();

    verify(() => invites.listCodes()).called(1);
  });

  for (final reason in [KickReason.kicked, KickReason.dissolved]) {
    testWidgets('${reason.name} shows left notice', (tester) async {
      await pumpHome(tester, fakeKicks: true);

      kicks.add(KickNotice('r1', reason));
      await tester.pump();
      await tester.pump();

      expect(find.text(en.room_left_notice), findsOneWidget);
    });
  }

  group('kicked while on a page of the room', () {
    const r1 = Room(
      id: 'r1',
      isOwner: false,
      status: RoomStatus.open,
      memberCount: 2,
      capacity: 5,
      members: [
        RoomMember(userId: 'u0', seatNo: 1, role: RoomRole.owner),
        RoomMember(userId: 'u1', seatNo: 2, role: RoomRole.member),
      ],
    );

    Future<GoRouter> openNotices(WidgetTester tester) async {
      await pumpHome(tester, fakeKicks: true, listed: [r1]);
      final router = ProviderScope.containerOf(
        tester.element(find.byType(HomeShell)),
      ).read(routerProvider);
      unawaited(router.push(Routes.noticePath('r1')));
      await tester.pumpAndSettle();
      expect(find.byType(NoticePage), findsOneWidget);
      return router;
    }

    testWidgets('goes back to the chat list and tells once', (tester) async {
      final router = await openNotices(tester);

      kicks.add(const KickNotice('r1', KickReason.kicked));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(router.state.uri.path, Routes.homeChat);
      expect(find.byType(NoticePage), findsNothing);
      expect(find.byType(ChatTab), findsOneWidget);
      expect(find.text(en.room_left_notice), findsOneWidget);
    });

    testWidgets('another room leaves the page open', (tester) async {
      final router = await openNotices(tester);

      kicks.add(const KickNotice('r2', KickReason.dissolved));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(router.state.uri.path, Routes.noticePath('r1'));
      expect(find.text(en.room_left_notice), findsOneWidget);
    });
  });

  testWidgets('left shows nothing', (tester) async {
    await pumpHome(tester, fakeKicks: true);

    kicks.add(const KickNotice('r1', KickReason.left));
    await tester.pump();
    await tester.pump();

    expect(find.text(en.room_left_notice), findsNothing);
  });

  testWidgets('the chat tab shows the total unread, hidden at zero', (
    tester,
  ) async {
    Badge badge() =>
        tester.widget<Badge>(find.byKey(const Key('chat-tab-unread')));
    for (final (count, shown) in [(0, null), (7, '7'), (250, '99+')]) {
      await tester.pumpWidget(const SizedBox());
      await pumpHome(
        tester,
        overrides: [unreadTotalProvider.overrideWithValue(count)],
      );
      expect(badge().isLabelVisible, shown != null);
      if (shown != null) {
        expect((badge().label! as Text).data, shown);
      }
    }
  });
}

class MockCoordinator extends Mock implements RealtimeCoordinator;

class _FailingSafety extends FakeSafetyRepository {
  new() {
    blocked.add(BlockedPerson(userId: 'a', blockedAt: DateTime.utc(2026, 12)));
  }

  bool fail = true;

  @override
  Future<List<BlockedPerson>> listBlocks() async {
    if (fail) throw const AppFailure('NETWORK');
    return await super.listBlocks();
  }
}
