import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/push/application/push_taps.dart';
import 'package:petbridge/features/push/data/push_platform.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';
import 'package:petbridge/features/room/data/room_repository.dart';

import '../../helpers/fakes.dart';
import '../../helpers/push_overrides.dart';
import '../widget/fake_widget_io.dart';
import 'fake_push_platform.dart';

const _me = Me(id: 'me', onboarded: true);

Room _room(String id) => Room(
  id: id,
  isOwner: true,
  status: RoomStatus.open,
  memberCount: 1,
  capacity: 5,
  members: const [],
);

void main() {
  group('routeForTap', () {
    PushTap tap(String type, {String? peer}) =>
        PushTap(type: type, roomId: 'r1', peerId: peer);

    test('maps every type', () {
      expect(
        routeForTap(tap('message', peer: 'p1')),
        Routes.dmPath('r1', 'p1'),
      );
      expect(routeForTap(tap('message')), Routes.noticePath('r1'));
      expect(routeForTap(tap('notice_reply')), Routes.noticePath('r1'));
      for (final t in [
        'member_joined',
        'checkin_nudge',
        'member_leaving',
        'member_returned',
        'kicked',
        'dissolved',
        'code_void',
      ]) {
        expect(routeForTap(tap(t)), Routes.home, reason: t);
      }
      expect(routeForTap(tap('widget.refresh')), isNull);
      expect(routeForTap(tap('widget_open')), Routes.home);
      expect(routeForTap(const PushTap(type: 'widget_open')), Routes.home);
      expect(routeForTap(tap('something_new')), isNull);
    });

    test('a message without a room goes nowhere', () {
      expect(routeForTap(const PushTap(type: 'message')), isNull);
    });
  });

  group('tapFromWidgetUri', () {
    test('widget uri parses the room', () {
      final tap = tapFromWidgetUri(Uri.parse('petbridge://widget?room=r1'));
      expect(tap?.type, 'widget_open');
      expect(tap?.roomId, 'r1');
    });

    test('widget uri without a room', () {
      final tap = tapFromWidgetUri(Uri.parse('petbridge://widget'));
      expect(tap?.type, 'widget_open');
      expect(tap?.roomId, isNull);
    });

    test('other uris are not widget taps', () {
      expect(tapFromWidgetUri(Uri.parse('https://widget?room=r1')), isNull);
      expect(tapFromWidgetUri(Uri.parse('petbridge://share/abc')), isNull);
    });
  });

  group('pushTapRouterProvider', () {
    late FakeWidgetLaunches launches;
    late FakePushPlatform platform;
    late FakeSessionController session;
    late MockRoomRepository rooms;
    late Completer<List<Room>> roomsLoad;
    late List<String> went;

    setUp(() {
      platform = FakePushPlatform();
      launches = FakeWidgetLaunches();
      session = FakeSessionController(const SessionReady(_me));
      rooms = MockRoomRepository();
      roomsLoad = Completer<List<Room>>();
      when(rooms.listMine).thenAnswer((_) => roomsLoad.future);
      went = [];
    });

    ProviderContainer make() => ProviderContainer(
      overrides: [
        ...pushOverrides(platform: platform, widgetLaunches: launches),
        sessionControllerProvider.overrideWith(() => session),
        roomRepositoryProvider.overrideWithValue(rooms),
        pushNavigateProvider.overrideWithValue(went.add),
      ],
    )..listen(pushTapRouterProvider, (_, _) {});

    Future<void> settle() => Future<void>.delayed(Duration.zero);

    test('room_tap_selects_room', () async {
      final c = make();
      addTearDown(c.dispose);
      roomsLoad.complete([_room('r1'), _room('r2')]);
      await settle();
      platform.tap(const PushTap(type: 'member_joined', roomId: 'r2'));
      await settle();
      expect(went, [Routes.home]);
      expect(c.read(selectedRoomIdProvider), 'r2');
    });

    test('dm_tap_opens_the_dm', () async {
      final c = make();
      addTearDown(c.dispose);
      roomsLoad.complete([_room('r1')]);
      await settle();
      platform.tap(const PushTap(type: 'message', roomId: 'r1', peerId: 'p'));
      await settle();
      expect(went, [Routes.dmPath('r1', 'p')]);
    });

    test('cold_start_waits_for_ready', () async {
      session = FakeSessionController(const SessionUnknown());
      platform.initial = const PushTap(type: 'message', roomId: 'r1');
      final c = make();
      addTearDown(c.dispose);
      await settle();
      expect(went, isEmpty);
      session.next = const SessionReady(_me);
      await settle();
      expect(went, isEmpty, reason: 'rooms still loading');
      roomsLoad.complete([_room('r1')]);
      await settle();
      await settle();
      expect(went, [Routes.noticePath('r1')]);
    });

    test('cold_start_missing_room_goes_home', () async {
      platform.initial = const PushTap(
        type: 'message',
        roomId: 'gone',
        peerId: 'p',
      );
      final c = make();
      addTearDown(c.dispose);
      roomsLoad.complete([_room('r1')]);
      await settle();
      await settle();
      expect(went, [Routes.home]);
      expect(c.read(selectedRoomIdProvider), isNot('gone'));
    });

    test('logout_drops_pending_tap', () async {
      session = FakeSessionController(const SessionUnknown());
      platform.initial = const PushTap(type: 'member_joined', roomId: 'r1');
      final c = make();
      addTearDown(c.dispose);
      await settle();
      session.next = const SessionUnauthenticated();
      await settle();
      session.next = const SessionReady(_me);
      roomsLoad.complete([_room('r1')]);
      await settle();
      await settle();
      expect(went, isEmpty);
    });

    test('widget_cold_start_selects_room', () async {
      session = FakeSessionController(const SessionUnknown());
      launches.first = Uri.parse('petbridge://widget?room=r2');
      final c = make();
      addTearDown(c.dispose);
      await settle();
      session.next = const SessionReady(_me);
      roomsLoad.complete([_room('r1'), _room('r2')]);
      await settle();
      await settle();
      expect(went, [Routes.home]);
      expect(c.read(selectedRoomIdProvider), 'r2');
    });

    test('widget_click_selects_room', () async {
      final c = make();
      addTearDown(c.dispose);
      roomsLoad.complete([_room('r1'), _room('r2')]);
      await settle();
      launches.click(Uri.parse('petbridge://widget?room=r2'));
      await settle();
      expect(went, [Routes.home]);
      expect(c.read(selectedRoomIdProvider), 'r2');
    });

    test('widget_click_missing_room_goes_home', () async {
      final c = make();
      addTearDown(c.dispose);
      roomsLoad.complete([_room('r1')]);
      await settle();
      launches.click(Uri.parse('petbridge://widget?room=gone'));
      await settle();
      expect(went, [Routes.home]);
      expect(c.read(selectedRoomIdProvider), isNot('gone'));
    });

    test('widget_click_signed_out_dropped', () async {
      session = FakeSessionController(const SessionUnauthenticated());
      final c = make();
      addTearDown(c.dispose);
      await settle();
      launches.click(Uri.parse('petbridge://widget?room=r1'));
      await settle();
      expect(went, isEmpty);
    });

    test('push_initial_tap_wins_over_widget', () async {
      platform.initial = const PushTap(type: 'message', roomId: 'r1');
      launches.first = Uri.parse('petbridge://widget?room=r2');
      final c = make();
      addTearDown(c.dispose);
      roomsLoad.complete([_room('r1'), _room('r2')]);
      await settle();
      await settle();
      expect(went, [Routes.noticePath('r1')]);
    });

    test('unknown_type_does_nothing', () async {
      final c = make();
      addTearDown(c.dispose);
      roomsLoad.complete([_room('r1')]);
      await settle();
      platform.tap(const PushTap(type: 'widget.refresh'));
      await settle();
      expect(went, isEmpty);
    });
  });
}
