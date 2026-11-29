import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/application/conversation_list.dart';
import 'package:petbridge/features/chat/data/chat_database.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';
import 'package:petbridge/features/room/data/room_repository.dart';

import '../../helpers/fakes.dart';
import 'chat_fixtures.dart';

/// A message in [kRoom] from [sender] (the user when it is `kMe`).
ChatMessage from(String sender, int minute, {Conversation? conversation}) =>
    ChatMessage(
      id: idAt(minute),
      conversation: conversation ?? DmConversation(kRoom, sender),
      senderId: sender,
      mine: sender == kMe,
      kind: MessageKind.text,
      srcLang: 'en',
      text: 'm$minute',
      polishRequested: false,
      createdAt: at(minute),
    );

RoomMember seat(String id, int no) => RoomMember(
  userId: id,
  seatNo: no,
  role: no == 1 ? RoomRole.owner : RoomRole.member,
  nickname: id,
  petType: 'thinker_owl',
);

void main() {
  late ChatDatabase db;
  late ChatStore store;

  setUp(() {
    db = memoryDatabase();
    store = ChatStore(db);
  });
  tearDown(() => db.close());

  Future<ProviderContainer> build({
    String ageBand = '18_plus',
    List<RoomMember>? members,
  }) async {
    final repo = MockRoomRepository();
    final list = members ?? [seat(kMe, 1), seat('a', 2), seat('b', 3)];
    when(repo.listMine).thenAnswer(
      (_) async => [
        Room(
          id: kRoom,
          isOwner: true,
          status: RoomStatus.open,
          memberCount: list.length,
          capacity: 5,
          members: list,
        ),
      ],
    );
    final c = ProviderContainer.test(
      overrides: [
        sessionControllerProvider.overrideWith(
          () => FakeSessionController(
            SessionReady(Me(id: kMe, onboarded: true, ageBand: ageBand)),
          ),
        ),
        roomRepositoryProvider.overrideWithValue(repo),
        wsClientProvider.overrideWithValue(null),
        chatStoreProvider.overrideWithValue(store),
      ],
    );
    await c.read(roomsProvider.future);
    c
      ..listen(conversationListProvider(kRoom), (_, _) {})
      ..listen(lastMessagesProvider(kRoom), (_, _) {});
    return c;
  }

  Future<List<String>> keys(ProviderContainer c) async {
    await c.read(lastMessagesProvider(kRoom).future);
    return [
      for (final r in c.read(conversationListProvider(kRoom)))
        r.conversation.key,
    ];
  }

  test('notice is first', () async {
    final c = await build();
    await store.upsert([from('b', 1)]);
    await c.read(lastMessagesProvider(kRoom).future);
    await pumpEventQueue();
    expect(await keys(c), ['room', 'b', 'a']);
  });

  test('members with messages by newest, then the rest by seat', () async {
    final c = await build(
      members: [seat(kMe, 1), seat('a', 2), seat('b', 3), seat('c', 4)],
    );
    await store.upsert([from('c', 1), from('b', 5), from('c', 3)]);
    await c.read(lastMessagesProvider(kRoom).future);
    await pumpEventQueue();
    expect(await keys(c), ['room', 'b', 'c', 'a']);
  });

  test('self is not listed', () async {
    final c = await build();
    expect(await keys(c), isNot(contains(kMe)));
  });

  test('a member who left is not listed', () async {
    final c = await build(members: [seat(kMe, 1), seat('a', 2)]);
    // A message from someone no longer in the room does not bring them back.
    await store.upsert([from('gone', 1)]);
    await pumpEventQueue();
    expect(await keys(c), ['room', 'a']);
  });

  test('minors only see the notice', () async {
    final c = await build(ageBand: '13_17');
    expect(await keys(c), ['room']);
    expect(c.read(dmAllowedProvider), isFalse);
  });

  group('previewText', () {
    final theirsDone = theirs(
      1,
      delivery: delivery(
        baseText: 'tr',
        polish: PolishStatus.done,
        polishedText: 'pol',
      ),
    );

    test('own messages show the original', () {
      expect(previewText(mine(1)), 'hello');
    });

    test('others show the polish, else the translation, else the original', () {
      expect(previewText(theirsDone), 'pol');
      expect(previewText(theirs(1, delivery: delivery(baseText: 'tr'))), 'tr');
      expect(
        previewText(
          theirs(
            1,
            delivery: delivery(
              baseText: 'tr',
              polish: PolishStatus.pending,
              polishedText: 'early',
            ),
          ),
        ),
        'tr',
      );
      expect(
        previewText(
          theirs(1, delivery: delivery(translation: TranslationStatus.pending)),
        ),
        'hi',
      );
      expect(previewText(theirs(1)), 'hi');
    });
  });
}
