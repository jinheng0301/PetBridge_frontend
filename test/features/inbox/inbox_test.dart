import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/realtime/ws_frame.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/chat/application/reactions.dart';
import 'package:petbridge/features/inbox/application/inbox.dart';
import 'package:petbridge/features/inbox/data/inbox_repository.dart';

import '../../helpers/fakes.dart';
import 'fake_inbox.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeInboxRepository repo;
  late StreamController<WsFrame> frames;
  late ProviderContainer c;

  setUp(() {
    repo = FakeInboxRepository();
    frames = StreamController<WsFrame>.broadcast();
    c = ProviderContainer(
      overrides: [
        sessionControllerProvider.overrideWith(
          () => FakeSessionController(
            const SessionReady(
              Me(id: 'me', onboarded: true, ageBand: '18_plus'),
            ),
          ),
        ),
        inboxRepositoryProvider.overrideWithValue(repo),
        realtimeFramesProvider.overrideWithValue(frames.stream),
      ],
    );
  });

  tearDown(() async {
    c.dispose();
    await frames.close();
  });

  test('unread follows the server and inbox.new', () async {
    c.listen(inboxUnreadProvider, (_, _) {});
    await pumpEventQueue();
    expect(c.read(inboxUnreadProvider), isFalse);

    frames.add(const WsFrame('inbox.new', d: {'id': 'x', 'kind': 'kicked'}));
    await pumpEventQueue();
    expect(c.read(inboxUnreadProvider), isTrue);
  });

  test('markRead and markAllRead update the list and the dot', () async {
    repo
      ..items = [entry('a', 'member_joined'), entry('b', 'kicked')]
      ..unread = true;
    c
      ..listen(inboxUnreadProvider, (_, _) {})
      ..listen(inboxProvider, (_, _) {});
    await pumpEventQueue();
    expect(c.read(inboxUnreadProvider), isTrue);

    await c.read(inboxProvider.notifier).markRead('a');
    expect(repo.readIds, ['a']);
    expect(c.read(inboxProvider).requireValue.map((e) => (e.id, e.read)), [
      ('a', true),
      ('b', false),
    ]);
    expect(c.read(inboxUnreadProvider), isTrue);

    await c.read(inboxProvider.notifier).markAllRead();
    expect(repo.readAllCalls, 1);
    expect(c.read(inboxProvider).requireValue.every((e) => e.read), isTrue);
    await pumpEventQueue();
    expect(c.read(inboxUnreadProvider), isFalse);
  });

  test('inbox.new reloads an open list', () async {
    c.listen(inboxProvider, (_, _) {});
    await pumpEventQueue();
    expect(c.read(inboxProvider).requireValue, isEmpty);
    repo.items = [entry('n', 'notice_new')];
    frames.add(const WsFrame('inbox.new', d: {'id': 'n'}));
    await pumpEventQueue();
    expect(c.read(inboxProvider).requireValue.single.id, 'n');
  });
}
