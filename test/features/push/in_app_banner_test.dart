import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/core/realtime/ws_frame.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/data/chat_repository.dart';
import 'package:petbridge/features/push/application/in_app_banner.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/room_live.dart';

import '../../helpers/fakes.dart';

class _MockChat extends Mock implements ChatRepository;

ChatMessage _msg(Conversation c, {String sender = 'mika', bool mine = false}) =>
    ChatMessage(
      id: 'm1',
      conversation: c,
      senderId: sender,
      senderNickname: sender == 'mika' ? 'Mika' : null,
      mine: mine,
      kind: MessageKind.text,
      srcLang: 'ja',
      text: 'secret letter text',
      polishRequested: false,
      createdAt: DateTime.utc(2026, 12, 6),
    );

WsFrame _joined(String user) => WsFrame(
  'member.joined',
  d: {
    'room_id': 'r1',
    'member': {'user_id': user, 'nickname': 'Kai', 'pet_type': 'clever_fox'},
  },
);
WsFrame _checkin(String user) =>
    WsFrame('checkin.updated', d: {'room_id': 'r1', 'user_id': user});
WsFrame _leaving(String user, {String? at}) => WsFrame(
  'member.leaving',
  d: {'room_id': 'r1', 'user_id': user, 'leaving_at': at},
);
const _messageFrame = WsFrame(
  'message.new',
  d: {'room_id': 'r1', 'message': <String, Object?>{}},
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('bannerFor', () {
    BannerEvent? run(
      WsFrame frame, {
      ChatMessage? message,
      String? path,
      String? selected,
      bool checkedIn = false,
      bool nudged = false,
    }) => bannerFor(
      me: 'me',
      roomId: 'r1',
      frame: frame,
      message: message,
      currentPath: path,
      selectedRoomId: selected,
      checkedInToday: checkedIn,
      nudgedToday: nudged,
    );

    test('dm_message_goes_to_the_dm', () {
      final e = run(
        _messageFrame,
        message: _msg(const DmConversation('r1', 'mika')),
      );
      expect(e?.kind, BannerKind.message);
      expect(e?.actorId, 'mika');
      expect(e?.route, Routes.dmPath('r1', 'mika'));
    });

    test('notice_message_goes_to_the_notice_board', () {
      final e = run(
        _messageFrame,
        message: _msg(const NoticeConversation('r1')),
      );
      expect(e?.route, Routes.noticePath('r1'));
    });

    test('joined_checkin_leaving_returned', () {
      expect(run(_joined('kai'))?.kind, BannerKind.joined);
      expect(run(_checkin('kai'))?.kind, BannerKind.checkin);
      expect(
        run(_leaving('kai', at: '2026-12-09T00:00:00Z'))?.kind,
        BannerKind.leaving,
      );
      expect(run(_leaving('kai'))?.kind, BannerKind.returned);
      expect(run(_joined('kai'))?.route, Routes.home);
    });

    test('own_events_never_banner', () {
      expect(
        run(
          _messageFrame,
          message: _msg(
            const NoticeConversation('r1'),
            sender: 'me',
            mine: true,
          ),
        ),
        isNull,
      );
      expect(run(_joined('me')), isNull);
      expect(run(_checkin('me')), isNull);
      expect(run(_leaving('me', at: '2026-12-09T00:00:00Z')), isNull);
    });

    test('undecodable_message_never_banners', () {
      expect(run(_messageFrame), isNull);
    });

    test('viewing_dm_suppresses', () {
      expect(
        run(
          _messageFrame,
          message: _msg(const DmConversation('r1', 'mika')),
          path: Routes.dmPath('r1', 'mika'),
        ),
        isNull,
      );
    });

    test('viewing_notice_suppresses', () {
      expect(
        run(
          _messageFrame,
          message: _msg(const NoticeConversation('r1')),
          path: Routes.noticePath('r1'),
        ),
        isNull,
      );
    });

    test('viewing_room_tab_same_room_suppresses', () {
      expect(run(_joined('kai'), path: Routes.home, selected: 'r1'), isNull);
    });

    test('other_room_on_room_tab_shows', () {
      expect(run(_joined('kai'), path: Routes.home, selected: 'r2'), isNotNull);
      expect(
        run(
          _messageFrame,
          message: _msg(const NoticeConversation('r1')),
          path: Routes.home,
          selected: 'r1',
        ),
        isNotNull,
        reason: 'the room tab does not show the notice board',
      );
    });

    test('checkin_only_when_not_checked_in_today', () {
      expect(run(_checkin('kai'), checkedIn: true), isNull);
      expect(run(_checkin('kai'), nudged: true), isNull);
    });
  });

  group('InAppBanner', () {
    late StreamController<LiveRoomEvent> events;
    late _MockChat chat;
    late String? path;
    late DateTime now;

    const me = Me(id: 'me', onboarded: true);

    setUp(() {
      events = StreamController<LiveRoomEvent>.broadcast();
      chat = _MockChat();
      path = Routes.homeChat;
      now = DateTime.utc(2026, 12, 6, 3);
      registerFallbackValue(<String, Object?>{});
    });

    void live(ProviderContainer c, {DateTime? myCheckin}) => c
        .read(roomLiveProvider('r1').notifier)
        .set(
          RoomLive(
            roomId: 'r1',
            lastSeq: 1,
            status: RoomStatus.open,
            memberCount: 2,
            capacity: 5,
            isOwner: false,
            members: [
              LiveMember(
                userId: 'me',
                seatNo: 1,
                role: RoomRole.owner,
                presence: Presence.online,
                checkinExpiresAt: myCheckin,
              ),
              const LiveMember(
                userId: 'kai',
                seatNo: 2,
                role: RoomRole.member,
                presence: Presence.online,
                nickname: 'Kai',
                petType: 'clever_fox',
              ),
            ],
          ),
        );

    ProviderContainer make(FakeAsync async) {
      final c = ProviderContainer(
        overrides: [
          sessionControllerProvider.overrideWith(
            () => FakeSessionController(const SessionReady(me)),
          ),
          liveRoomEventsProvider.overrideWithValue(events.stream),
          chatRepositoryProvider.overrideWithValue(chat),
          currentLocationProvider.overrideWithValue(() => path),
          clockProvider.overrideWithValue(() => now.add(async.elapsed)),
          serverClockProvider.overrideWithValue(() => now.add(async.elapsed)),
        ],
      )..listen(inAppBannerProvider, (_, _) {});
      live(c);
      async.flushMicrotasks();
      return c;
    }

    void send(FakeAsync async, WsFrame f) {
      events.add((roomId: 'r1', frame: f));
      async.flushMicrotasks();
    }

    test('shows_with_nickname_and_pet', () {
      fakeAsync((async) {
        final c = make(async);
        send(async, _checkin('kai'));
        final shown = c.read(inAppBannerProvider);
        expect(shown?.kind, BannerKind.checkin);
        expect(shown?.nickname, 'Kai');
        expect(shown?.petType, 'clever_fox');
        expect(shown?.roomId, 'r1');
        c.dispose();
      });
    });

    test('message_uses_sender_from_the_message', () {
      fakeAsync((async) {
        when(() => chat.decode(any()))
            .thenReturn(_msg(const DmConversation('r1', 'mika')));
        final c = make(async);
        send(async, _messageFrame);
        expect(c.read(inAppBannerProvider)?.nickname, 'Mika');
        expect(c.read(inAppBannerProvider)?.route, Routes.dmPath('r1', 'mika'));
        c.dispose();
      });
    });

    test('clears_after_3s', () {
      fakeAsync((async) {
        final c = make(async);
        send(async, _joined('kai'));
        async.elapse(const Duration(milliseconds: 2900));
        expect(c.read(inAppBannerProvider), isNotNull);
        async.elapse(const Duration(milliseconds: 200));
        expect(c.read(inAppBannerProvider), isNull);
        c.dispose();
      });
    });

    test('newer_replaces_older', () {
      fakeAsync((async) {
        final c = make(async);
        send(async, _joined('kai'));
        async.elapse(const Duration(seconds: 2));
        send(async, _leaving('kai', at: '2026-12-09T00:00:00Z'));
        expect(c.read(inAppBannerProvider)?.kind, BannerKind.leaving);
        async.elapse(const Duration(seconds: 2));
        expect(c.read(inAppBannerProvider), isNotNull, reason: 'own 3 s');
        c.dispose();
      });
    });

    test('checkin_once_per_room_per_day', () {
      fakeAsync((async) {
        final c = make(async);
        send(async, _checkin('kai'));
        c.read(inAppBannerProvider.notifier).dismiss();
        send(async, _checkin('kai'));
        expect(c.read(inAppBannerProvider), isNull);
        c.dispose();
      });
    });

    test('checked_in_today_never_nudges', () {
      fakeAsync((async) {
        final c = make(async);
        live(c, myCheckin: now.add(const Duration(hours: 10)));
        send(async, _checkin('kai'));
        expect(c.read(inAppBannerProvider), isNull);
        c.dispose();
      });
    });

    test('paused_app_never_shows', () {
      fakeAsync((async) {
        final binding = TestWidgetsFlutterBinding.instance;
        final c = make(async);
        [
          AppLifecycleState.inactive,
          AppLifecycleState.hidden,
          AppLifecycleState.paused,
        ].forEach(binding.handleAppLifecycleStateChanged);
        send(async, _joined('kai'));
        expect(c.read(inAppBannerProvider), isNull);
        [
          AppLifecycleState.hidden,
          AppLifecycleState.inactive,
          AppLifecycleState.resumed,
        ].forEach(binding.handleAppLifecycleStateChanged);
        c.dispose();
      });
    });

    test('dismiss_clears_at_once', () {
      fakeAsync((async) {
        final c = make(async);
        send(async, _joined('kai'));
        c.read(inAppBannerProvider.notifier).dismiss();
        expect(c.read(inAppBannerProvider), isNull);
        c.dispose();
      });
    });
  });
}
