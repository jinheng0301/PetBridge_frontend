import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/app/app.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/chat_sender.dart';
import 'package:petbridge/features/chat/application/chat_sync.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/application/conversation_entries.dart';
import 'package:petbridge/features/chat/application/phrases_provider.dart';
import 'package:petbridge/features/chat/application/reactions.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';
import 'package:petbridge/features/chat/data/reaction_repository.dart';
import 'package:petbridge/features/chat/presentation/dm_page.dart';
import 'package:petbridge/features/chat/presentation/notice_page.dart';
import 'package:petbridge/features/chat/presentation/replies_page.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/room_live.dart';
import 'package:petbridge/features/room/data/room_repository.dart';
import 'package:petbridge/features/safety/application/blocks.dart';
import 'package:petbridge/features/safety/data/safety_repository.dart';

import '../../helpers/fakes.dart';
import 'chat_fixtures.dart';
import 'fake_reactions.dart';

/// The five UI languages.
const kLocales = [
  Locale('en'),
  Locale('ja'),
  Locale('ko'),
  Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
  Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
];

/// The book the app ships with.
Future<PhraseBook> bundledPhrases() async => PhraseBook.tryParse(
  jsonDecode(await rootBundle.loadString('assets/phrases/phrases.json')),
)!;

class MockChatSender extends Mock implements ChatSender;

class MockChatSync extends Mock implements ChatSync;

/// What the store would emit for a conversation; [set] emits a new list.
class FakeEntries {
  List<ChatEntry> current = const [];
  final _changes = StreamController<List<ChatEntry>>.broadcast();

  Stream<List<ChatEntry>> stream() async* {
    yield current;
    yield* _changes.stream;
  }

  void set(List<ChatEntry> entries) {
    current = entries;
    _changes.add(entries);
  }

  Future<void> close() => _changes.close();
}

RoomMember seat(String id, int no, {String? nickname, String? petType}) =>
    RoomMember(
      userId: id,
      seatNo: no,
      role: no == 1 ? RoomRole.owner : RoomRole.member,
      nickname: nickname,
      petType: petType ?? 'thinker_owl',
    );

Room room(List<RoomMember> members) => Room(
  id: kRoom,
  isOwner: true,
  status: RoomStatus.open,
  memberCount: members.length,
  capacity: 5,
  members: members,
);

/// [members] as the room's live state, as after a snapshot.
RoomLive live(List<RoomMember> members) => RoomLive(
  roomId: kRoom,
  lastSeq: 1,
  status: RoomStatus.open,
  memberCount: members.length,
  capacity: 5,
  isOwner: true,
  members: [
    for (final m in members)
      LiveMember(
        userId: m.userId,
        nickname: m.nickname,
        petType: m.petType,
        seatNo: m.seatNo,
        role: m.role,
        presence: Presence.online,
      ),
  ],
);

/// A chat page in a router with a stand-in list at `/home/chat`, the store
/// replaced by [entries], and mocked sync and sender.
class ChatPageHarness {
  new();

  final repo = MockRoomRepository();
  final safety = FakeSafetyRepository();
  final sync = MockChatSync();
  final sender = MockChatSender();
  final reactions = FakeReactionRepository();
  final entries = <Conversation, FakeEntries>{};
  final notices = StreamController<SendNotice>.broadcast();
  final sent = <(Conversation, String)>[];

  /// The `polish` flag of every text sent, in step with [sent].
  final sentPolish = <bool>[];

  /// `(conversation, phraseId, localText)` of every phrase sent.
  final sentPhrases = <(Conversation, String, String)>[];
  DateTime now = kT0;
  late GoRouter router;

  FakeEntries of(Conversation c) => entries.putIfAbsent(c, FakeEntries.new);

  void setUp() {
    registerFallbackValue(kDm);
    registerFallbackValue(theirs(0));
    when(() => sync.openConversation(any())).thenAnswer((_) async {});
    when(() => sync.loadOlder(any())).thenAnswer((_) async => false);
    when(() => sender.notices).thenAnswer((_) => notices.stream);
    when(() => sender.sendText(any(), any(), polish: any(named: 'polish')))
        .thenAnswer((inv) async {
          sent.add((
            inv.positionalArguments[0] as Conversation,
            inv.positionalArguments[1] as String,
          ));
          sentPolish.add(inv.namedArguments[#polish]! as bool);
        });
    when(() => sync.polish(any())).thenAnswer((_) async {});
    when(() => sender.sendPhrase(any(), any(), any())).thenAnswer((inv) async {
      sentPhrases.add((
        inv.positionalArguments[0] as Conversation,
        inv.positionalArguments[1] as String,
        inv.positionalArguments[2] as String,
      ));
    });
    when(() => sender.retry(any())).thenAnswer((_) async {});
    when(() => sender.discard(any())).thenAnswer((_) async {});
  }

  Future<void> tearDown() async {
    await notices.close();
    for (final e in entries.values) {
      await e.close();
    }
  }

  void listRooms(List<Room> rooms) =>
      when(repo.listMine).thenAnswer((_) async => rooms);

  Future<void> pump(
    WidgetTester tester,
    String location, {
    String ageBand = '18_plus',
    String? petType = 'happy_shiba',
    bool withSender = true,
    String? nativeLang,
    List<Override> overrides = const [],
  }) async {
    router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(path: Routes.homeChat, builder: (_, _) => const Text('LIST')),
        GoRoute(
          path: Routes.report,
          builder: (_, s) => Text('REPORT ${s.uri.query}'),
        ),
        GoRoute(
          path: Routes.roomNotice,
          builder: (_, s) => NoticePage(roomId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: Routes.noticeReplies,
          builder: (_, s) => RepliesPage(
            roomId: s.pathParameters['id']!,
            noticeId: s.pathParameters['messageId']!,
          ),
        ),
        GoRoute(
          path: Routes.roomDm,
          builder: (_, s) => DmPage(
            roomId: s.pathParameters['id']!,
            peerId: s.pathParameters['userId']!,
          ),
        ),
      ],
    );
    // Real I/O: not inside the test's fake time.
    final phrases = (await tester.runAsync(bundledPhrases))!;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionControllerProvider.overrideWith(
            () => FakeSessionController(
              SessionReady(
                Me(
                  id: kMe,
                  onboarded: true,
                  ageBand: ageBand,
                  petType: petType,
                  nativeLang: nativeLang,
                ),
              ),
            ),
          ),
          roomRepositoryProvider.overrideWithValue(repo),
          safetyRepositoryProvider.overrideWithValue(safety),
          blockEffectsProvider.overrideWithValue((
            dropMessages: (_) async {},
            restoreHistory: (_) async {},
          )),
          wsClientProvider.overrideWithValue(null),
          chatStoreProvider.overrideWithValue(null),
          chatSyncProvider.overrideWithValue(sync),
          chatSenderProvider.overrideWithValue(withSender ? sender : null),
          conversationEntriesProvider.overrideWith((ref, c) => of(c).stream()),
          clockProvider.overrideWithValue(() => now),
          phrasesProvider.overrideWith((ref) => phrases),
          reactionRepositoryProvider.overrideWithValue(reactions),
          realtimeFramesProvider.overrideWithValue(const Stream.empty()),
          ...overrides,
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Navigator).first));
}

/// An unsent item that failed and may be retried.
UnsentEntry failed(String clientMsgId, {Conversation conversation = kDm}) =>
    UnsentEntry(
      unsent(
        clientMsgId,
        conversation: conversation,
        state: OutboxState.failed,
        errorCode: 'NETWORK',
      ),
    );
