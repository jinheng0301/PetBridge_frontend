import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/app/app.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/chat/application/reactions.dart';
import 'package:petbridge/features/inbox/data/inbox_repository.dart';
import 'package:petbridge/features/inbox/presentation/inbox_page.dart';
import 'package:petbridge/features/room/data/room_repository.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';
import '../chat/chat_page_harness.dart' show kLocales, room, seat;
import 'fake_inbox.dart';

void main() {
  late FakeInboxRepository repo;
  late MockRoomRepository rooms;
  late GoRouter router;

  setUp(() {
    repo = FakeInboxRepository();
    rooms = MockRoomRepository();
    when(rooms.listMine).thenAnswer(
      (_) async => [
        room([seat('me', 1, nickname: 'Aki'), seat('peer', 2)]),
      ],
    );
  });

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    router = GoRouter(
      initialLocation: Routes.inbox,
      routes: [
        GoRoute(path: Routes.inbox, builder: (_, _) => const InboxPage()),
        GoRoute(path: Routes.home, builder: (_, _) => const Text('HOME')),
        GoRoute(
          path: Routes.roomNotice,
          builder: (_, s) => Text('NOTICE ${s.pathParameters['id']}'),
        ),
        GoRoute(
          path: Routes.noticeReplies,
          builder: (_, s) => Text('REPLIES ${s.pathParameters['messageId']}'),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionControllerProvider.overrideWith(
            () => FakeSessionController(
              const SessionReady(
                Me(id: 'me', onboarded: true, ageBand: '18_plus'),
              ),
            ),
          ),
          inboxRepositoryProvider.overrideWithValue(repo),
          realtimeFramesProvider.overrideWithValue(const Stream.empty()),
          roomRepositoryProvider.overrideWithValue(rooms),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('unread rows are tinted with a dot; read rows are plain', (
    tester,
  ) async {
    repo.items = [
      entry('a', 'member_joined'),
      entry('b', 'kicked', read: true),
    ];
    await pump(tester);
    expect(find.byKey(const ValueKey('inbox-dot-a')), findsOneWidget);
    expect(find.byKey(const ValueKey('inbox-dot-b')), findsNothing);
    final a = tester.widget<Material>(
      find.byKey(const ValueKey('inbox-row-a')),
    );
    final b = tester.widget<Material>(
      find.byKey(const ValueKey('inbox-row-b')),
    );
    expect(a.color, isNot(b.color));
  });

  testWidgets('tap marks read and goes where the kind says', (tester) async {
    repo.items = [
      entry('reply', 'notice_reply', noticeId: 'n1'),
      entry('new', 'notice_new', noticeId: 'n2'),
      entry('join', 'member_joined'),
      entry('kick', 'kicked'),
    ];
    String at() =>
        router.routerDelegate.currentConfiguration.last.matchedLocation;

    await pump(tester);
    await tester.tap(find.byKey(const ValueKey('inbox-row-kick')));
    await tester.pumpAndSettle();
    expect(at(), Routes.inbox);

    await tester.tap(find.byKey(const ValueKey('inbox-row-reply')));
    await tester.pumpAndSettle();
    expect(find.text('REPLIES n1'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('inbox-row-new')));
    await tester.pumpAndSettle();
    expect(find.text('NOTICE r1'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('inbox-row-join')));
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);
    expect(repo.readIds, ['kick', 'reply', 'new', 'join']);
  });

  testWidgets('a room the user is no longer in shows the gone toast', (
    tester,
  ) async {
    repo.items = [entry('x', 'notice_new', roomId: 'gone', noticeId: 'n')];
    await pump(tester);
    await tester.tap(find.byKey(const ValueKey('inbox-row-x')));
    await tester.pump();
    await tester.pump();
    expect(find.text(en.chat_notice_gone), findsOneWidget);
  });

  testWidgets('read all clears the dots', (tester) async {
    repo.items = [entry('a', 'member_joined'), entry('b', 'checkin_nudge')];
    await pump(tester);
    await tester.tap(find.text(en.inbox_read_all));
    await tester.pumpAndSettle();
    expect(repo.readAllCalls, 1);
    expect(find.byKey(const ValueKey('inbox-dot-a')), findsNothing);
    expect(find.byKey(const ValueKey('inbox-dot-b')), findsNothing);
  });

  testWidgets('reaction rows count people; rows name the room', (tester) async {
    repo.items = [
      entry(
        'r',
        'notice_reaction',
        actor: 'Mimi',
        actorCount: 3,
        roomId: 'other',
        owner: 'Ken',
      ),
    ];
    await pump(tester);
    expect(
      find.text(en.inbox_notice_reaction_many('Mimi', 3, 2)),
      findsOneWidget,
    );
    expect(find.textContaining(en.room_title_of('Ken')), findsOneWidget);
  });

  testWidgets('empty inbox says so', (tester) async {
    await pump(tester);
    expect(find.text(en.inbox_empty), findsOneWidget);
  });

  for (final locale in kLocales) {
    testWidgets('every kind has text in $locale', (tester) async {
      const kinds = [
        'notice_new',
        'notice_reply',
        'notice_reaction',
        'member_joined',
        'kicked',
        'dissolved',
        'code_void',
        'checkin_nudge',
        'member_leaving',
        'member_returned',
      ];
      repo.items = [for (final k in kinds) entry(k, k, noticeId: 'n')];
      await pump(tester, locale: locale);
      final l = lookupAppLocalizations(locale);
      for (final k in kinds) {
        final text = inboxText(l, repo.items.firstWhere((e) => e.kind == k));
        expect(text, isNotEmpty, reason: k);
      }
    });
  }
}
