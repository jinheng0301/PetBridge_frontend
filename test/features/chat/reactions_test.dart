import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/realtime/ws_frame.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/chat/application/reactions.dart';
import 'package:petbridge/features/chat/data/reaction_repository.dart';

import '../../helpers/fakes.dart';
import 'chat_fixtures.dart';
import 'fake_reactions.dart';

void main() {
  late FakeReactionRepository repo;
  late StreamController<WsFrame> frames;
  late ProviderContainer c;

  setUp(() {
    repo = FakeReactionRepository();
    frames = StreamController<WsFrame>.broadcast();
    c = ProviderContainer(
      overrides: [
        sessionControllerProvider.overrideWith(
          () => FakeSessionController(
            const SessionReady(
              Me(id: kMe, onboarded: true, ageBand: '18_plus'),
            ),
          ),
        ),
        reactionRepositoryProvider.overrideWithValue(repo),
        realtimeFramesProvider.overrideWithValue(frames.stream),
      ],
    );
  });

  tearDown(() async {
    c.dispose();
    await frames.close();
  });

  ReactionsController ctl() => c.read(reactionsProvider(kRoom).notifier);
  Map<String, List<Reaction>> state() => c.read(reactionsProvider(kRoom));

  test('load fills counts for the ids', () async {
    c.listen(reactionsProvider(kRoom), (_, _) {});
    repo.answer = {
      'n1': [const Reaction('joy', 2, mine: true)],
    };
    await ctl().load(['n1', 'n2']);
    expect(repo.loads, [
      ['n1', 'n2'],
    ]);
    expect(state()['n1'], [const Reaction('joy', 2, mine: true)]);
  });

  test('toggle is optimistic and rolls back on error', () async {
    c.listen(reactionsProvider(kRoom), (_, _) {});
    final done = ctl().toggle('n1', 'joy');
    expect(state()['n1'], [const Reaction('joy', 1, mine: true)]);
    await done;
    expect(repo.sets, [('n1', 'joy', true)]);

    repo.fail = const AppFailure(AppFailure.network);
    await expectLater(ctl().toggle('n1', 'joy'), throwsA(isA<AppFailure>()));
    expect(state()['n1'], [const Reaction('joy', 1, mine: true)]);
  });

  test('own echo event is not double counted', () async {
    c.listen(reactionsProvider(kRoom), (_, _) {});
    await ctl().toggle('n1', 'heart');
    frames.add(
      const WsFrame(
        'notice.reaction',
        d: {
          'room_id': kRoom,
          'message_id': 'n1',
          'emoji': 'heart',
          'user_id': kMe,
          'op': 'add',
        },
      ),
    );
    // ignore: cascade_invocations, two separate events.
    frames.add(
      const WsFrame(
        'notice.reaction',
        d: {
          'room_id': kRoom,
          'message_id': 'n1',
          'emoji': 'heart',
          'user_id': kPeer,
          'op': 'add',
        },
      ),
    );
    await pumpEventQueue();
    expect(state()['n1'], [const Reaction('heart', 2, mine: true)]);

    frames.add(
      const WsFrame(
        'notice.reaction',
        d: {
          'room_id': kRoom,
          'message_id': 'n1',
          'emoji': 'heart',
          'user_id': kPeer,
          'op': 'remove',
        },
      ),
    );
    await pumpEventQueue();
    expect(state()['n1'], [const Reaction('heart', 1, mine: true)]);
  });

  test("another room's event is ignored", () async {
    c.listen(reactionsProvider(kRoom), (_, _) {});
    frames.add(
      const WsFrame(
        'notice.reaction',
        d: {
          'room_id': 'r2',
          'message_id': 'n1',
          'emoji': 'joy',
          'user_id': kPeer,
          'op': 'add',
        },
      ),
    );
    await pumpEventQueue();
    expect(state(), isEmpty);
  });

  test('reload after a snapshot replaces counts', () async {
    c.listen(reactionsProvider(kRoom), (_, _) {});
    repo.answer = {
      'n1': [const Reaction('joy', 1)],
    };
    await ctl().load(['n1']);
    repo.answer = {
      'n1': [const Reaction('sad', 4)],
    };
    frames.add(const WsFrame('room.snapshot', d: {'room_id': kRoom}));
    await pumpEventQueue();
    expect(repo.loads.last, ['n1']);
    expect(state()['n1'], [const Reaction('sad', 4)]);
  });

  test('cards asking together become one request', () async {
    c.listen(reactionsProvider(kRoom), (_, _) {});
    ctl()
      ..request('n1')
      ..request('n2')
      ..request('n1');
    await pumpEventQueue();
    expect(repo.loads, [
      ['n1', 'n2'],
    ]);
  });

  test('a failed load is asked again later', () async {
    c.listen(reactionsProvider(kRoom), (_, _) {});
    repo.failLoad = true;
    ctl().request('n1');
    await pumpEventQueue();
    repo.failLoad = false;
    ctl().request('n1');
    await pumpEventQueue();
    expect(repo.loads, [
      ['n1'],
      ['n1'],
    ]);
  });

  test('order follows the fixed six', () {
    expect(reactionEmojis.keys, [
      'thumbs_up',
      'heart',
      'joy',
      'wow',
      'sad',
      'pray',
    ]);
    expect(reactionEmojis.values.join(), '👍❤️😂😮😢🙏');
  });
}
