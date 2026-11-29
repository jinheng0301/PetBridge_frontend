import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/application/conversation_entries.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';
import 'package:petbridge/features/room/data/room_repository.dart';

import '../../helpers/fakes.dart';
import 'chat_fixtures.dart';
import 'chat_page_harness.dart' show room, seat;

void main() {
  late FakeSessionController session;
  late MockRoomRepository repo;
  late List<Room> listed;
  late ProviderContainer c;

  setUp(() async {
    session = FakeSessionController(
      const SessionReady(Me(id: kMe, onboarded: true, ageBand: '18_plus')),
    );
    repo = MockRoomRepository();
    listed = [
      room([seat(kMe, 1), seat(kPeer, 2)]),
    ];
    when(repo.listMine).thenAnswer((_) async => listed);
    c = ProviderContainer(
      overrides: [
        sessionControllerProvider.overrideWith(() => session),
        roomRepositoryProvider.overrideWithValue(repo),
      ],
    )..listen(roomsProvider, (_, _) {});
    await c.read(roomsProvider.future);
  });
  tearDown(() => c.dispose());

  void type(Conversation conversation, String text) =>
      c.read(draftProvider(conversation).notifier).set(text);

  test('each conversation has its own', () {
    type(kDm, 'to Yuki');
    type(kNotice, 'to all');

    expect(c.read(draftProvider(kDm)), 'to Yuki');
    expect(c.read(draftProvider(kNotice)), 'to all');
    expect(c.read(draftProvider(const DmConversation('r2', kPeer))), '');
  });

  test('another user starts without them', () {
    type(kDm, 'mine');

    session.current = const SessionReady(
      Me(id: 'other', onboarded: true, ageBand: '18_plus'),
    );
    expect(c.read(draftProvider(kDm)), '');
  });

  test('leaving the room takes them along', () async {
    type(kDm, 'mine');
    type(kNotice, 'all');

    listed = [];
    await c.read(roomsProvider.notifier).refresh();
    expect(c.read(draftProvider(kDm)), '');
    expect(c.read(draftProvider(kNotice)), '');
  });

  test('a page that is gone may still set it', () {
    final draft = c.read(draftProvider(kDm).notifier);
    session.current = const SessionReady(
      Me(id: 'other', onboarded: true, ageBand: '18_plus'),
    );
    c.read(draftProvider(kDm));
    expect(() => draft.set('late'), returnsNormally);
  });
}
