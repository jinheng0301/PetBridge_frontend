import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/app/app.dart';
import 'package:petbridge/app/router/app_router.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';
import 'package:petbridge/features/chat/presentation/chat_tab.dart';
import 'package:petbridge/features/chat/presentation/dm_page.dart';
import 'package:petbridge/features/chat/presentation/notice_page.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/data/room_repository.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';

const _adult = Me(id: 'me', onboarded: true, ageBand: '18_plus');
const _minor = Me(id: 'me', onboarded: true, ageBand: '13_17');

Room _room(String id) => Room(
  id: id,
  isOwner: true,
  status: RoomStatus.open,
  memberCount: 2,
  capacity: 5,
  members: const [
    RoomMember(userId: 'me', seatNo: 1, role: RoomRole.owner),
    RoomMember(userId: 'peer', seatNo: 2, role: RoomRole.member),
  ],
);

void main() {
  late MockRoomRepository repo;

  setUp(() {
    repo = MockRoomRepository();
    when(repo.listMine).thenAnswer((_) async => [_room('r1')]);
  });

  Future<GoRouter> pump(
    WidgetTester tester, {
    Me user = _adult,
    String? open,
  }) async {
    late GoRouter router;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionControllerProvider.overrideWith(
            () => FakeSessionController(SessionReady(user)),
          ),
          roomRepositoryProvider.overrideWithValue(repo),
          wsClientProvider.overrideWithValue(null),
          chatStoreProvider.overrideWithValue(null),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            router = ref.watch(routerProvider);
            return MaterialApp.router(
              routerConfig: router,
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    router.go(Routes.homeChat);
    await tester.pumpAndSettle();
    if (open != null) {
      unawaited(router.push(open));
      await tester.pumpAndSettle();
    }
    return router;
  }

  String location(GoRouter router) =>
      router.routerDelegate.currentConfiguration.last.matchedLocation;

  test('paths', () {
    expect(Routes.noticePath('r1'), '/room/r1/notice');
    expect(Routes.dmPath('r1', 'u2'), '/room/r1/dm/u2');
  });

  testWidgets('the chat tab replaces the placeholder', (tester) async {
    await pump(tester);
    expect(find.byType(ChatTab), findsOneWidget);
  });

  testWidgets('an adult opens a private chat and the notices', (tester) async {
    final router = await pump(tester, open: Routes.dmPath('r1', 'peer'));
    expect(find.byType(DmPage), findsOneWidget);
    expect(location(router), Routes.dmPath('r1', 'peer'));

    router.go(Routes.homeChat);
    await tester.pumpAndSettle();
    unawaited(router.push(Routes.noticePath('r1')));
    await tester.pumpAndSettle();
    expect(find.byType(NoticePage), findsOneWidget);
  });

  testWidgets('a minor in a private chat goes back to /home/chat', (
    tester,
  ) async {
    final router = await pump(
      tester,
      user: _minor,
      open: Routes.dmPath('r1', 'peer'),
    );
    expect(location(router), Routes.homeChat);
    expect(find.byType(DmPage), findsNothing);
  });

  testWidgets('a minor may open the notices', (tester) async {
    await pump(tester, user: _minor, open: Routes.noticePath('r1'));
    expect(find.byType(NoticePage), findsOneWidget);
  });

  testWidgets('a private chat with oneself goes back to /home/chat', (
    tester,
  ) async {
    final router = await pump(tester, open: Routes.dmPath('r1', 'me'));
    expect(location(router), Routes.homeChat);
  });

  testWidgets('a room that is not listed goes back to /home/chat', (
    tester,
  ) async {
    final router = await pump(tester, open: Routes.dmPath('gone', 'peer'));
    expect(location(router), Routes.homeChat);

    unawaited(router.push(Routes.noticePath('gone')));
    await tester.pumpAndSettle();
    expect(location(router), Routes.homeChat);
  });

  testWidgets('a failed first room load shows retry instead of leaving', (
    tester,
  ) async {
    var calls = 0;
    when(repo.listMine).thenAnswer((_) async {
      // The first load (the tab) works; the page is entered with a fresh
      // failure below.
      if (calls++ < 1) throw const AppFailure(AppFailure.network);
      return [_room('r1')];
    });
    final router = await pump(tester);
    expect(find.text(en.common_retry), findsOneWidget);

    unawaited(router.push(Routes.dmPath('r1', 'peer')));
    await tester.pumpAndSettle();
    expect(location(router), Routes.dmPath('r1', 'peer'));
    expect(find.text(en.common_retry), findsOneWidget);

    await tester.tap(find.text(en.common_retry));
    await tester.pumpAndSettle();
    expect(find.byType(DmPage), findsOneWidget);
    expect(location(router), Routes.dmPath('r1', 'peer'));
  });
}
