import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/core/analytics/analytics.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/core/realtime/ws_client.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/invite/data/invite_repository.dart';
import 'package:petbridge/features/room/application/celebration.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/room_admin.dart';
import 'package:petbridge/features/room/application/room_live.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';
import 'package:petbridge/features/room/data/room_repository.dart';

import '../../helpers/fake_analytics.dart';
import '../../helpers/fakes.dart';
import 'fake_ws_client.dart';

Room room(String id, {bool own = false}) => Room(
  id: id,
  isOwner: own,
  status: RoomStatus.open,
  memberCount: 2,
  capacity: 5,
  members: const [],
);

Map<String, Object?> member(String userId, int seat) => {
  'user_id': userId,
  'seat_no': seat,
  'role': seat == 1 ? 'owner' : 'member',
  'presence': 'online',
  'nickname': userId,
};

Map<String, Object?> snapshot(String roomId, {int seq = 1}) => {
  'room_id': roomId,
  'seq': seq,
  'room': {
    'id': roomId,
    'status': 'open',
    'member_count': 2,
    'capacity': 5,
    'is_owner': roomId == 'own',
    'members': [member('u1', 1), member('u2', 2)],
  },
};

void main() {
  late FakeAnalytics analytics;
  setUp(() => analytics = FakeAnalytics());
  TestWidgetsFlutterBinding.ensureInitialized();

  const me = Me(id: 'u1', onboarded: true);
  final t0 = DateTime.utc(2026, 11, 23, 12);

  late MockRoomRepository repo;
  late MockInviteRepository invites;
  late FakeSessionController session;
  late List<FakeWsClient> clients;
  late List<Room> listed;

  FakeWsClient client() => clients.last;

  setUp(() {
    repo = MockRoomRepository();
    invites = MockInviteRepository();
    clients = [];
    listed = [room('own', own: true), room('other')];
    when(() => repo.listMine()).thenAnswer((_) async => listed);
    when(() => invites.listCodes()).thenAnswer((_) async => []);
  });

  /// A container with the coordinator alive and the rooms loaded; the
  /// socket is not `ready` yet.
  ProviderContainer make(FakeAsync async) {
    session = FakeSessionController(const SessionReady(me));
    final c = ProviderContainer.test(
      overrides: [
        sessionControllerProvider.overrideWith(() => session),
        roomRepositoryProvider.overrideWithValue(repo),
        analyticsProvider.overrideWithValue(analytics),
        inviteRepositoryProvider.overrideWithValue(invites),
        clockProvider.overrideWithValue(() => t0.add(async.elapsed)),
        wsClientFactoryProvider.overrideWithValue(() {
          final client = FakeWsClient();
          clients.add(client);
          return client;
        }),
      ],
    )..listen(realtimeCoordinatorProvider, (_, _) {});
    async.flushMicrotasks();
    return c;
  }

  void ready(FakeAsync async) {
    client().moveTo(WsConnState.ready);
    async.flushMicrotasks();
  }

  /// [make] then [ready], with the repository calls so far forgotten.
  ProviderContainer makeReady(FakeAsync async) {
    final c = make(async);
    ready(async);
    clearInteractions(repo);
    clearInteractions(invites);
    return c;
  }

  void push(FakeAsync async, String t, Map<String, Object?> d, {int? seq}) {
    client().push(t, d, seq: seq);
    async.flushMicrotasks();
  }

  String subIdFor(String roomId) => client().sent
      .lastWhere((f) => f.t == 'room.sub' && f.d['room_id'] == roomId)
      .id!;

  void lifecycle(WidgetsBinding binding, List<AppLifecycleState> states) =>
      states.forEach(binding.handleAppLifecycleStateChanged);

  const toBackground = [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ];
  const toForeground = [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ];

  test('subscribes every listed room when ready', () {
    fakeAsync((async) {
      make(async);
      expect(client().calls, ['start']);
      expect(client().sent, isEmpty);

      ready(async);

      expect(client().sentRooms('room.sub'), ['own', 'other']);
    });
  });

  test('unsubscribes a room that left the list', () {
    fakeAsync((async) {
      final c = makeReady(async);
      push(async, 'room.snapshot', snapshot('other'));
      expect(c.read(roomLiveProvider('other')), isNotNull);

      listed = [room('own', own: true)];
      c.read(roomsProvider.notifier).refresh().ignore();
      async.flushMicrotasks();

      expect(client().sentRooms('room.unsub'), ['other']);
      expect(c.read(roomLiveProvider('other')), isNull);

      listed = [room('own', own: true), room('new')];
      c.read(roomsProvider.notifier).refresh().ignore();
      async.flushMicrotasks();
      expect(client().sentRooms('room.sub'), ['own', 'other', 'new']);
    });
  });

  test('snapshot fills roomLiveProvider', () {
    fakeAsync((async) {
      final c = makeReady(async);
      expect(c.read(roomLiveProvider('own')), isNull);

      push(async, 'room.snapshot', snapshot('own', seq: 7));

      final live = c.read(roomLiveProvider('own'))!;
      expect(live.lastSeq, 7);
      expect(live.isOwner, isTrue);
      expect(live.members.map((m) => m.userId), ['u1', 'u2']);
      expect(live.members.first.presence, Presence.online);
    });
  });

  test('member.joined triggers one merged rooms refresh', () {
    fakeAsync((async) {
      final c = makeReady(async);
      push(async, 'room.snapshot', snapshot('own'));
      for (var seq = 2; seq <= 4; seq++) {
        push(async, 'member.joined', {
          'room_id': 'own',
          'member': member('u$seq', seq),
        }, seq: seq);
        async.elapse(const Duration(milliseconds: 100));
      }
      expect(c.read(roomLiveProvider('own'))!.memberCount, 4);

      async.elapse(const Duration(milliseconds: 199));
      verifyNever(() => repo.listMine());
      async.elapse(const Duration(milliseconds: 1));
      verify(() => repo.listMine()).called(1);

      async.elapse(const Duration(seconds: 2));
      verifyNever(() => repo.listMine());
    });
  });

  test('resubscribe requests within 1s are merged', () {
    fakeAsync((async) {
      makeReady(async);
      async.elapse(const Duration(seconds: 2));

      for (var i = 0; i < 3; i++) {
        push(async, 'resync', {'room_id': 'own'});
        async.elapse(const Duration(milliseconds: 100));
      }
      // The ready sub, then the first resync at once.
      expect(client().sentRooms('room.sub'), ['own', 'other', 'own']);

      async.elapse(const Duration(milliseconds: 699));
      expect(client().sentRooms('room.sub'), hasLength(3));
      async.elapse(const Duration(milliseconds: 1));
      // The other two in one, a second after the first.
      expect(client().sentRooms('room.sub'), ['own', 'other', 'own', 'own']);

      async.elapse(const Duration(seconds: 3));
      expect(client().sentRooms('room.sub'), hasLength(4));
    });
  });

  test('gap timer resubscribes after 1s', () {
    fakeAsync((async) {
      final c = makeReady(async);
      push(async, 'room.snapshot', snapshot('own'));
      async.elapse(const Duration(seconds: 2));

      push(async, 'member.joined', {
        'room_id': 'own',
        'member': member('u3', 3),
      }, seq: 3);
      push(async, 'member.joined', {
        'room_id': 'own',
        'member': member('u4', 4),
      }, seq: 4);
      expect(c.read(roomLiveProvider('own'))!.buffered, hasLength(2));

      async.elapse(const Duration(milliseconds: 999));
      expect(client().sentRooms('room.sub'), ['own', 'other']);
      async.elapse(const Duration(milliseconds: 1));

      // One timer per gap, so one resubscribe.
      expect(client().sentRooms('room.sub'), ['own', 'other', 'own']);
      expect(c.read(roomLiveProvider('own'))!.buffered, isEmpty);
      async.elapse(const Duration(seconds: 3));
      expect(client().sentRooms('room.sub'), hasLength(3));
    });
  });

  test('gap filled in time does not resubscribe', () {
    fakeAsync((async) {
      final c = makeReady(async);
      push(async, 'room.snapshot', snapshot('own'));
      push(async, 'member.left', {'room_id': 'own', 'user_id': 'u2'}, seq: 3);
      async.elapse(const Duration(milliseconds: 500));
      push(async, 'member.joined', {
        'room_id': 'own',
        'member': member('u3', 3),
      }, seq: 2);
      expect(c.read(roomLiveProvider('own'))!.lastSeq, 3);

      async.elapse(const Duration(seconds: 2));

      expect(client().sentRooms('room.sub'), ['own', 'other']);
    });
  });

  test('pet.action reaches petActions of its room', () {
    fakeAsync((async) {
      final c = makeReady(async);
      final coordinator = c.read(realtimeCoordinatorProvider);
      final other = <PetAction>[];
      final own = <PetAction>[];
      coordinator.petActions('other').listen(other.add);
      coordinator.petActions('own').listen(own.add);

      push(async, 'pet.action', {
        'room_id': 'other',
        'from_user_id': 'u2',
        'target_user_id': 'u3',
        'action': 'tap',
      });

      expect(own, isEmpty);
      expect(other.single.targetUserId, 'u3');
      expect(other.single.fromUserId, 'u2');
    });
  });

  test('tapPet emits local action and sends pet.tap', () {
    fakeAsync((async) {
      final c = makeReady(async);
      final coordinator = c.read(realtimeCoordinatorProvider);
      final actions = <PetAction>[];
      coordinator.petActions('other').listen(actions.add);

      expect(coordinator.tapPet('other', 'u2'), isTrue);
      async.flushMicrotasks();

      expect(actions.single.targetUserId, 'u2');
      expect(actions.single.fromUserId, isNull);
      final tap = client().sent.last;
      expect(tap.t, 'pet.tap');
      expect(tap.d, {'room_id': 'other', 'target_user_id': 'u2'});
      expect(analytics.events, [AnalyticsEvent.petTapped(own: false)]);
    });
  });

  test('tapping own pet plays locally only', () {
    fakeAsync((async) {
      final c = makeReady(async);
      final coordinator = c.read(realtimeCoordinatorProvider);
      final actions = <PetAction>[];
      coordinator.petActions('own').listen(actions.add);

      expect(coordinator.tapPet('own', 'u1'), isFalse);
      async.flushMicrotasks();

      expect(actions.single.targetUserId, 'u1');
      expect(client().sentRooms('pet.tap'), isEmpty);
      expect(analytics.events, [AnalyticsEvent.petTapped(own: true)]);
    });
  });

  test('same target within 500ms sends once', () {
    fakeAsync((async) {
      final c = makeReady(async);
      final coordinator = c.read(realtimeCoordinatorProvider);
      final actions = <PetAction>[];
      coordinator.petActions('other').listen(actions.add);

      expect(coordinator.tapPet('other', 'u2'), isTrue);
      async.elapse(const Duration(milliseconds: 499));
      expect(coordinator.tapPet('other', 'u2'), isFalse);
      async.elapse(const Duration(milliseconds: 1));
      expect(coordinator.tapPet('other', 'u2'), isTrue);
      async.flushMicrotasks();

      expect(actions, hasLength(3));
      expect(client().sentRooms('pet.tap'), hasLength(2));
    });
  });

  test('taps across pets are capped at two per second', () {
    fakeAsync((async) {
      final c = makeReady(async);
      final coordinator = c.read(realtimeCoordinatorProvider);
      final actions = <PetAction>[];
      coordinator.petActions('other').listen(actions.add);

      expect(coordinator.tapPet('other', 'u2'), isTrue);
      async.elapse(const Duration(milliseconds: 600));
      expect(coordinator.tapPet('other', 'u3'), isTrue);
      expect(coordinator.tapPet('other', 'u4'), isFalse);
      async.elapse(const Duration(milliseconds: 399));
      expect(coordinator.tapPet('other', 'u5'), isFalse);
      async.elapse(const Duration(milliseconds: 1));
      // The first tap is a second old now; the second one still counts.
      expect(coordinator.tapPet('other', 'u5'), isTrue);
      expect(coordinator.tapPet('other', 'u6'), isFalse);
      async.flushMicrotasks();

      expect(actions, hasLength(6));
      expect(
        [
          for (final f in client().sent)
            if (f.t == 'pet.tap') f.d['target_user_id'],
        ],
        ['u2', 'u3', 'u5'],
      );
    });
  });

  test('room.kicked clears room, selects own room and emits notice', () {
    fakeAsync((async) {
      final c = makeReady(async);
      final kicks = <KickNotice>[];
      c.read(realtimeCoordinatorProvider).kicks.listen(kicks.add);
      c.read(selectedRoomIdProvider.notifier).select('other');
      push(async, 'room.snapshot', snapshot('other'));

      listed = [room('own', own: true)];
      push(async, 'room.kicked', {'room_id': 'other', 'reason': 'kicked'});

      expect(c.read(roomLiveProvider('other')), isNull);
      expect(c.read(selectedRoomIdProvider), 'own');
      expect(client().sentRooms('room.unsub'), ['other']);
      expect(kicks.single.roomId, 'other');
      expect(kicks.single.reason, KickReason.kicked);

      async.elapse(const Duration(milliseconds: 500));
      verify(() => repo.listMine()).called(1);
      expect(c.read(roomsProvider).value!.map((r) => r.id), ['own']);

      // Late frames for the room are dropped, and not unsubscribed twice.
      push(async, 'room.snapshot', snapshot('other'));
      expect(c.read(roomLiveProvider('other')), isNull);
      expect(client().sentRooms('room.unsub'), ['other']);
    });
  });

  test('left kick emits notice with reason left', () {
    fakeAsync((async) {
      final c = makeReady(async);
      final kicks = <KickNotice>[];
      c.read(realtimeCoordinatorProvider).kicks.listen(kicks.add);

      push(async, 'room.kicked', {'room_id': 'other', 'reason': 'left'});
      push(async, 'room.kicked', {'room_id': 'own', 'reason': 'dissolved'});

      expect(kicks.map((k) => (k.roomId, k.reason)), [
        ('other', KickReason.left),
        ('own', KickReason.dissolved),
      ]);
    });
  });

  test('room vanishing on resume emits kicked notice', () {
    fakeAsync((async) {
      final binding = TestWidgetsFlutterBinding.instance;
      final c = makeReady(async);
      final kicks = <KickNotice>[];
      c.read(realtimeCoordinatorProvider).kicks.listen(kicks.add);
      push(async, 'room.snapshot', snapshot('other'));

      // Removed while in the background: no room.kicked ever arrives.
      lifecycle(binding, toBackground);
      listed = [room('own', own: true)];
      lifecycle(binding, toForeground);
      async.flushMicrotasks();

      expect(kicks.map((k) => (k.roomId, k.reason)), [
        ('other', KickReason.kicked),
      ]);
      expect(c.read(roomLiveProvider('other')), isNull);
    });
  });

  test('own leave does not emit notice', () {
    fakeAsync((async) {
      final c = makeReady(async);
      final kicks = <KickNotice>[];
      c.read(realtimeCoordinatorProvider).kicks.listen(kicks.add);
      when(() => repo.leave('other')).thenAnswer((_) async {
        listed = [room('own', own: true)];
      });

      c.read(roomAdminProvider).leave('other').ignore();
      async.flushMicrotasks();
      expect(c.read(roomsProvider).value!.map((r) => r.id), ['own']);

      // Even when a late room.kicked (`left`) follows.
      push(async, 'room.kicked', {'room_id': 'other', 'reason': 'left'});
      async.elapse(const Duration(seconds: 1));

      expect(kicks, isEmpty);
    });
  });

  test('own room vanishing emits no notice', () {
    fakeAsync((async) {
      final c = makeReady(async);
      final kicks = <KickNotice>[];
      c.read(realtimeCoordinatorProvider).kicks.listen(kicks.add);

      listed = [room('other')];
      c.read(roomsProvider.notifier).refresh().ignore();
      async.flushMicrotasks();

      expect(kicks, isEmpty);
    });
  });

  test('ROOM_NOT_FOUND on sub acts as kicked without notice', () {
    fakeAsync((async) {
      final c = makeReady(async);
      final kicks = <KickNotice>[];
      c.read(realtimeCoordinatorProvider).kicks.listen(kicks.add);
      c.read(selectedRoomIdProvider.notifier).select('other');
      push(async, 'room.snapshot', snapshot('other'));

      push(async, 'error', {
        'ref': subIdFor('other'),
        'code': 'ROOM_NOT_FOUND',
      });
      async.elapse(const Duration(milliseconds: 500));

      expect(c.read(roomLiveProvider('other')), isNull);
      expect(c.read(selectedRoomIdProvider), 'own');
      expect(client().sentRooms('room.unsub'), ['other']);
      verify(() => repo.listMine()).called(1);
      expect(kicks, isEmpty);
    });
  });

  test('RATE_LIMITED on sub retries after 1s', () {
    fakeAsync((async) {
      makeReady(async);

      push(async, 'error', {'ref': subIdFor('own'), 'code': 'RATE_LIMITED'});
      async.elapse(const Duration(milliseconds: 999));
      expect(client().sentRooms('room.sub'), ['own', 'other']);
      async.elapse(const Duration(milliseconds: 1));

      expect(client().sentRooms('room.sub'), ['own', 'other', 'own']);
    });
  });

  test('INTERNAL on sub retries after 1s', () {
    fakeAsync((async) {
      final c = makeReady(async);
      final signals = <ChatSignal>[];
      c.read(realtimeCoordinatorProvider).chatSignals.listen(signals.add);

      push(async, 'error', {'ref': subIdFor('own'), 'code': 'INTERNAL'});
      // The server dropped the subscription.
      expect((signals.single as RoomsStale).roomId, 'own');
      async.elapse(const Duration(milliseconds: 999));
      expect(client().sentRooms('room.sub'), ['own', 'other']);
      async.elapse(const Duration(milliseconds: 1));

      expect(client().sentRooms('room.sub'), ['own', 'other', 'own']);
    });
  });

  test('resync without room_id resubscribes all', () {
    fakeAsync((async) {
      makeReady(async);
      async.elapse(const Duration(seconds: 2));

      push(async, 'resync', {});

      expect(client().sentRooms('room.sub'), ['own', 'other', 'own', 'other']);
    });
  });

  test('code.invalidated refreshes codes', () {
    fakeAsync((async) {
      makeReady(async);

      push(async, 'code.invalidated', {
        'room_id': 'own',
        'reason': 'room_full',
      });

      verify(() => invites.listCodes()).called(1);
    });
  });

  test('frames for unlisted room are dropped', () {
    fakeAsync((async) {
      final c = makeReady(async);
      final actions = <PetAction>[];
      c
          .read(realtimeCoordinatorProvider)
          .petActions('ghost')
          .listen(actions.add);

      push(async, 'room.snapshot', snapshot('ghost'));
      push(async, 'presence.update', {
        'room_id': 'ghost',
        'user_id': 'u2',
        'status': 'offline',
      });
      push(async, 'pet.action', {
        'room_id': 'ghost',
        'from_user_id': 'u2',
        'target_user_id': 'u1',
        'action': 'tap',
      });

      expect(c.read(roomLiveProvider('ghost')), isNull);
      expect(actions, isEmpty);
      // One unsub for the stray subscription, not one per frame.
      expect(client().sentRooms('room.unsub'), ['ghost']);
    });
  });

  test('session leaving ready stops client and clears live rooms', () {
    fakeAsync((async) {
      final c = makeReady(async);
      push(async, 'room.snapshot', snapshot('own'));
      final first = client();

      session.current = const SessionUnauthenticated();
      async.flushMicrotasks();
      c.read(realtimeCoordinatorProvider);
      async.flushMicrotasks();

      expect(first.disposed, isTrue);
      expect(c.read(wsClientProvider), isNull);
      expect(c.read(roomLiveProvider('own')), isNull);

      listed = [room('mine2', own: true)];
      session.current = const SessionReady(Me(id: 'u9', onboarded: true));
      async.flushMicrotasks();
      c.read(realtimeCoordinatorProvider);
      async.flushMicrotasks();

      expect(clients, hasLength(2));
      expect(client().calls, ['start']);
      ready(async);
      expect(client().sentRooms('room.sub'), ['mine2']);
      expect(first.sentRooms('room.sub'), ['own', 'other']);
    });
  });

  test('reconnecting shows only after 3s', () {
    fakeAsync((async) {
      final c = makeReady(async);
      expect(c.read(wsReconnectingProvider), isFalse);

      client().moveTo(WsConnState.disconnected);
      async.elapse(const Duration(milliseconds: 2999));
      expect(c.read(wsReconnectingProvider), isFalse);
      client().moveTo(WsConnState.connecting);
      async.elapse(const Duration(milliseconds: 1));
      expect(c.read(wsReconnectingProvider), isTrue);

      ready(async);
      expect(c.read(wsReconnectingProvider), isFalse);
    });
  });

  test('paused closes and hides notice, resumed reconnects and refreshes', () {
    fakeAsync((async) {
      final binding = TestWidgetsFlutterBinding.instance;
      final c = makeReady(async);

      lifecycle(binding, toBackground);
      async.elapse(const Duration(seconds: 5));
      expect(client().calls, ['start', 'pause']);
      expect(c.read(wsReconnectingProvider), isFalse);

      lifecycle(binding, toForeground);
      async.flushMicrotasks();
      expect(client().calls, ['start', 'pause', 'resume']);
      verify(() => repo.listMine()).called(1);

      async.elapse(const Duration(seconds: 3));
      expect(c.read(wsReconnectingProvider), isTrue);
      ready(async);
      expect(c.read(wsReconnectingProvider), isFalse);
    });
  });

  test('inactive alone does not close the socket', () {
    fakeAsync((async) {
      final binding = TestWidgetsFlutterBinding.instance;
      makeReady(async);

      lifecycle(binding, const [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]);
      async.flushMicrotasks();

      expect(client().calls, isNot(contains('pause')));
    });
  });

  group('chat signals', () {
    List<ChatSignal> signalsOf(ProviderContainer c) {
      final signals = <ChatSignal>[];
      c.read(realtimeCoordinatorProvider).chatSignals.listen(signals.add);
      return signals;
    }

    test('message frames of listed rooms are signalled', () {
      fakeAsync((async) {
        final c = makeReady(async);
        final signals = signalsOf(c);

        for (final t in [
          'message.new',
          'message.translated',
          'message.polished',
        ]) {
          push(async, t, {'room_id': 'other', 'message': <String, Object?>{}});
        }
        push(async, 'message.removed', {'room_id': 'own', 'message_id': 'm1'});
        push(async, 'presence.update', {
          'room_id': 'own',
          'user_id': 'u2',
          'status': 'offline',
        });

        expect(signals.map((s) => (s as ChatFrame).frame.t), [
          'message.new',
          'message.translated',
          'message.polished',
          'message.removed',
        ]);
        expect((signals.last as ChatFrame).frame.d['message_id'], 'm1');
      });
    });

    test("unlisted room's message frame is dropped", () {
      fakeAsync((async) {
        final c = makeReady(async);
        final signals = signalsOf(c);

        push(async, 'message.new', {
          'room_id': 'ghost',
          'message': <String, Object?>{},
        });
        push(async, 'message.new', {'message': <String, Object?>{}});

        expect(signals, isEmpty);
        // The existing late-frame path.
        expect(client().sentRooms('room.unsub'), ['ghost']);
      });
    });

    test('snapshot signals RoomSynced', () {
      fakeAsync((async) {
        final c = makeReady(async);
        final live = <RoomLive?>[];
        final signals = <ChatSignal>[];
        c.read(realtimeCoordinatorProvider).chatSignals.listen((s) {
          signals.add(s);
          live.add(c.read(roomLiveProvider('own')));
        });

        push(async, 'room.snapshot', snapshot('own'));

        expect((signals.single as RoomSynced).roomId, 'own');
        expect(live.single, isNotNull);
      });
    });

    test('a snapshot after leaving ready signals no RoomSynced', () {
      fakeAsync((async) {
        final c = makeReady(async);
        final signals = signalsOf(c);

        client().moveTo(WsConnState.disconnected);
        push(async, 'room.snapshot', snapshot('own'));

        expect(signals.single, isA<RoomsStale>());
        expect(c.read(roomLiveProvider('own')), isNotNull);
      });
    });

    test('signals keep the order of the frames', () {
      fakeAsync((async) {
        final c = makeReady(async);
        final signals = signalsOf(c);

        client()
          ..push('message.new', {'room_id': 'own'})
          ..push('room.snapshot', snapshot('own'))
          ..push('message.removed', {'room_id': 'own', 'message_id': 'm1'})
          ..push('resync', {'room_id': 'own'});
        async.flushMicrotasks();

        expect(signals.map((s) => s.runtimeType), [
          ChatFrame,
          RoomSynced,
          ChatFrame,
          RoomsStale,
        ]);
      });
    });

    test('leaving ready signals stale for all', () {
      fakeAsync((async) {
        final c = make(async);
        final signals = signalsOf(c);
        client()
          ..moveTo(WsConnState.connecting)
          ..moveTo(WsConnState.connected);
        ready(async);
        expect(signals, isEmpty);

        client()
          ..moveTo(WsConnState.disconnected)
          ..moveTo(WsConnState.connecting);
        async.flushMicrotasks();

        expect(signals.map((s) => (s as RoomsStale).roomId), [null]);
      });
    });

    test('pausing signals stale for all', () {
      fakeAsync((async) {
        final binding = TestWidgetsFlutterBinding.instance;
        final c = makeReady(async);
        final signals = signalsOf(c);

        lifecycle(binding, toBackground);
        async.flushMicrotasks();
        expect(signals.map((s) => (s as RoomsStale).roomId), [null]);

        lifecycle(binding, toForeground);
        async.flushMicrotasks();
      });
    });

    test('a displaced client signals stale too', () {
      fakeAsync((async) {
        final c = makeReady(async);
        final signals = signalsOf(c);

        client()
          ..halted = true
          ..moveTo(WsConnState.disconnected);
        async.flushMicrotasks();

        expect(signals.single, isA<RoomsStale>());
      });
    });

    test('resync signals stale for its room', () {
      fakeAsync((async) {
        final c = makeReady(async);
        final signals = signalsOf(c);

        push(async, 'resync', {'room_id': 'own'});
        push(async, 'resync', {});

        expect(signals.map((s) => (s as RoomsStale).roomId), ['own', null]);
      });
    });

    test('closes with the coordinator', () {
      fakeAsync((async) {
        final c = makeReady(async);
        var done = false;
        c
            .read(realtimeCoordinatorProvider)
            .chatSignals
            .listen((_) {}, onDone: () => done = true);

        session.current = const SessionUnauthenticated();
        c.read(realtimeCoordinatorProvider);
        async.flushMicrotasks();

        expect(done, isTrue);
      });
    });
  });

  group('celebrations', () {
    final expires = DateTime.utc(2026, 11, 24, 16);

    CheckinOutcome outcome({
      bool already = false,
      int bonus = 0,
      List<String> unlocked = const [],
      int energy = 150,
    }) => CheckinOutcome(
      already: already,
      energyGained: 10,
      bonusGained: bonus,
      expiresAt: expires,
      energyTotal: energy,
      nextThreshold: 220,
      unlocked: unlocked,
    );

    Map<String, Object?> checkin(String user, {int bonus = 0}) => {
      'room_id': 'own',
      'user_id': user,
      'checkin_expires_at': expires.toIso8601String(),
      'energy_total': 150,
      'next_threshold': 220,
      'energy_gained': 10,
      'bonus_gained': bonus,
    };

    Map<String, Object?> unlocked(String item) => {
      'room_id': 'own',
      'item_id': item,
      'unlocked_at': expires.toIso8601String(),
    };

    /// Ready, own room subscribed and its snapshot in; collects the own
    /// room's celebrations.
    (ProviderContainer, List<Celebration>) setUpRoom(FakeAsync async) {
      final c = makeReady(async);
      push(async, 'room.snapshot', snapshot('own'));
      final got = <Celebration>[];
      c.read(realtimeCoordinatorProvider).celebrations('own').listen(got.add);
      return (c, got);
    }

    test('self check-in celebrates once', () {
      fakeAsync((async) {
        final (c, got) = setUpRoom(async);
        c
            .read(realtimeCoordinatorProvider)
            .applyCheckin(
              'own',
              outcome(bonus: 20, unlocked: ['string_lights']),
            );
        async.flushMicrotasks();
        push(async, 'decor.unlocked', unlocked('string_lights'));
        push(async, 'checkin.updated', checkin('u1', bonus: 20));

        expect(got, hasLength(2));
        expect(
          got[0],
          isA<SelfCheckedIn>()
              .having((e) => e.energyGained, 'gained', 10)
              .having((e) => e.bonusGained, 'bonus', 20),
        );
        expect(
          got[1],
          isA<DecorUnlocked>().having((e) => e.itemId, 'id', 'string_lights'),
        );
        final live = c.read(roomLiveProvider('own'))!;
        expect(live.progress.energyTotal, 150);
        expect(live.decor.keys, ['string_lights']);
        expect(live.members.first.checkinExpiresAt, expires);
      });
    });

    test('event first, response second', () {
      fakeAsync((async) {
        final (c, got) = setUpRoom(async);
        push(async, 'decor.unlocked', unlocked('string_lights'));
        c
            .read(realtimeCoordinatorProvider)
            .applyCheckin('own', outcome(unlocked: ['string_lights']));
        async.flushMicrotasks();

        expect(got.map((e) => e.runtimeType), [DecorUnlocked, SelfCheckedIn]);
      });
    });

    test('an unlock that beats the response waits for it', () {
      fakeAsync((async) {
        final (c, got) = setUpRoom(async);
        final coordinator = c.read(realtimeCoordinatorProvider)
          ..beginCheckin('own');
        push(async, 'decor.unlocked', unlocked('string_lights'));
        expect(got, isEmpty);
        expect(c.read(roomLiveProvider('own'))!.decor.keys, ['string_lights']);

        coordinator.applyCheckin('own', outcome(unlocked: ['string_lights']));
        async.flushMicrotasks();
        expect(got.map((e) => e.runtimeType), [SelfCheckedIn, DecorUnlocked]);

        coordinator.endCheckin('own');
        async.flushMicrotasks();
        expect(got, hasLength(2));
      });
    });

    test('a failed check-in releases the held unlocks', () {
      fakeAsync((async) {
        final (c, got) = setUpRoom(async);
        final coordinator = c.read(realtimeCoordinatorProvider)
          ..beginCheckin('own');
        push(async, 'decor.unlocked', unlocked('string_lights'));
        expect(got, isEmpty);
        coordinator.endCheckin('own');
        async.flushMicrotasks();
        expect(got.single, isA<DecorUnlocked>());
      });
    });

    test('already true celebrates nothing', () {
      fakeAsync((async) {
        final (c, got) = setUpRoom(async);
        c
            .read(realtimeCoordinatorProvider)
            .applyCheckin('own', outcome(already: true));
        async.flushMicrotasks();
        expect(got, isEmpty);
        expect(c.read(roomLiveProvider('own'))!.progress.energyTotal, 150);
      });
    });

    test("other member's check-in", () {
      fakeAsync((async) {
        final (_, got) = setUpRoom(async);
        push(async, 'checkin.updated', checkin('u2', bonus: 20));
        expect(
          got.single,
          isA<OtherCheckedIn>()
              .having((e) => e.userId, 'user', 'u2')
              .having((e) => e.bonusGained, 'bonus', 20),
        );
      });
    });

    test('own check-in from another device is silent but unlocks show', () {
      fakeAsync((async) {
        final (c, got) = setUpRoom(async);
        push(async, 'checkin.updated', checkin('u1', bonus: 20));
        expect(got, isEmpty);
        expect(c.read(roomLiveProvider('own'))!.progress.energyTotal, 150);
        push(async, 'decor.unlocked', unlocked('string_lights'));
        expect(got.single, isA<DecorUnlocked>());
      });
    });

    test('snapshot never celebrates', () {
      fakeAsync((async) {
        final (_, got) = setUpRoom(async);
        final s = snapshot('own', seq: 2);
        final roomMap = {...s['room']! as Map<String, Object?>};
        roomMap['decor'] = [unlocked('floor_lamp')];
        push(async, 'room.snapshot', {...s, 'room': roomMap});
        expect(got, isEmpty);
      });
    });

    test('unknown item is silent', () {
      fakeAsync((async) {
        final (_, got) = setUpRoom(async);
        push(async, 'decor.unlocked', unlocked('mystery_item'));
        expect(got, isEmpty);
      });
    });

    test('before the snapshot nothing is built', () {
      fakeAsync((async) {
        final c = makeReady(async);
        final got = <Celebration>[];
        c.read(realtimeCoordinatorProvider)
          ..celebrations('own').listen(got.add)
          ..applyCheckin('own', outcome(unlocked: ['string_lights']));
        async.flushMicrotasks();
        expect(c.read(roomLiveProvider('own')), isNull);
        expect(got.single, isA<SelfCheckedIn>());
      });
    });
  });

  group('liveEvents', () {
    test('snapshot_never_live', () {
      fakeAsync((async) {
        final c = makeReady(async);
        final seen = <String>[];
        c
            .read(realtimeCoordinatorProvider)
            .liveEvents
            .listen((e) => seen.add('${e.roomId} ${e.frame.t}'));
        push(async, 'room.snapshot', snapshot('other'));
        expect(seen, isEmpty);
        c.dispose();
      });
    });

    test('carries_member_checkin_and_message_frames', () {
      fakeAsync((async) {
        final c = makeReady(async);
        final seen = <String>[];
        c
            .read(realtimeCoordinatorProvider)
            .liveEvents
            .listen((e) => seen.add('${e.roomId} ${e.frame.t}'));
        push(async, 'room.snapshot', snapshot('other'));
        push(async, 'member.joined', {
          'room_id': 'other',
          'member': member('u3', 3),
        }, seq: 2);
        push(async, 'member.leaving', {
          'room_id': 'other',
          'user_id': 'u2',
          'leaving_at': '2026-11-26T12:00:00Z',
        }, seq: 3);
        push(async, 'checkin.updated', {
          'room_id': 'other',
          'user_id': 'u2',
          'checkin_expires_at': '2026-11-24T00:00:00Z',
          'energy_total': 10,
          'energy_gained': 10,
          'bonus_gained': 0,
        });
        push(async, 'message.new', {
          'room_id': 'other',
          'message': <String, Object?>{},
        });
        push(async, 'presence.update', {
          'room_id': 'other',
          'user_id': 'u2',
          'status': 'offline',
        });
        expect(seen, [
          'other member.joined',
          'other member.leaving',
          'other checkin.updated',
          'other message.new',
        ]);
        c.dispose();
      });
    });
  });
  group('widgetTouches', () {
    test('widget_touches_for_content_frames', () {
      fakeAsync((async) {
        final c = makeReady(async);
        final seen = <String>[];
        c.read(realtimeCoordinatorProvider).widgetTouches.listen(seen.add);
        push(async, 'room.snapshot', snapshot('other'));
        push(async, 'member.joined', {
          'room_id': 'other',
          'member': member('u3', 3),
        }, seq: 2);
        push(async, 'member.leaving', {
          'room_id': 'other',
          'user_id': 'u2',
          'leaving_at': '2026-11-26T12:00:00Z',
        }, seq: 3);
        push(async, 'presence.update', {
          'room_id': 'other',
          'user_id': 'u2',
          'status': 'offline',
        });
        push(async, 'message.new', {
          'room_id': 'other',
          'message': <String, Object?>{},
        });
        push(async, 'message.removed', {
          'room_id': 'other',
          'message_id': 'm1',
        });
        push(async, 'member.left', {
          'room_id': 'other',
          'user_id': 'u3',
        }, seq: 4);
        push(async, 'pet.action', {'room_id': 'other', 'target_user_id': 'u2'});
        expect(seen, List.filled(6, 'other'));
        c.dispose();
      });
    });

    test('snapshot_does_not_touch_widget', () {
      fakeAsync((async) {
        final c = makeReady(async);
        final seen = <String>[];
        c.read(realtimeCoordinatorProvider).widgetTouches.listen(seen.add);
        push(async, 'room.snapshot', snapshot('other'));
        expect(seen, isEmpty);
        c.dispose();
      });
    });
  });
}
