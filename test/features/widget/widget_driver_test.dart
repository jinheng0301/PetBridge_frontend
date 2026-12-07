import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/storage/prefs_store.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/onboarding/application/ui_locale.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';
import 'package:petbridge/features/safety/application/blocks.dart';
import 'package:petbridge/features/widget/application/widget_driver.dart';
import 'package:petbridge/features/widget/application/widget_sync.dart';
import 'package:petbridge/features/widget/domain/widget_view.dart';

import '../../helpers/fakes.dart';
import 'fake_widget_io.dart';

const _me = Me(id: 'me', onboarded: true, nativeLang: 'ja');

Room _room(String id, {bool own = true, String? owner}) => Room(
  id: id,
  isOwner: own,
  status: RoomStatus.open,
  memberCount: 2,
  capacity: 5,
  members: [
    if (owner != null)
      RoomMember(
        userId: 'o-$id',
        seatNo: 1,
        role: RoomRole.owner,
        nickname: owner,
      ),
  ],
);

class _Rooms extends RoomsController {
  new(this._initial);
  final List<Room> _initial;

  @override
  Future<List<Room>> build() async => _initial;

  void put(List<Room> rooms) => state = AsyncData(rooms);
}

class _Blocks extends Blocks {
  @override
  Future<List<BlockedPerson>> build() async => const [];

  void put(List<BlockedPerson> list) => state = AsyncData(list);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeWidgetSource source;
  late FakeWidgetCache cache;
  late FakeWidgetSink sink;
  late FakeSessionController session;
  late _Rooms rooms;
  late _Blocks blocks;
  late StreamController<String> touches;

  setUp(() {
    source = FakeWidgetSource();
    cache = FakeWidgetCache();
    sink = FakeWidgetSink();
    session = FakeSessionController(const SessionReady(_me));
    rooms = _Rooms([_room('own')]);
    blocks = _Blocks();
    touches = StreamController<String>.broadcast();
  });

  ProviderContainer make() {
    final prefs = stubPrefs('ja');
    return ProviderContainer(
      overrides: [
        sessionControllerProvider.overrideWith(() => session),
        prefsStoreProvider.overrideWithValue(prefs),
        roomsProvider.overrideWith(() => rooms),
        blocksProvider.overrideWith(() => blocks),
        widgetTouchesProvider.overrideWithValue(touches.stream),
        widgetSyncProvider.overrideWith(
          (ref) => WidgetSync(
            source: source,
            cache: cache,
            sink: sink,
            privacy: () async => false,
            l10n: () => lookupAppLocalizations(ref.read(uiLocaleProvider)),
            localeTag: () => 'ja',
            now: DateTime.now,
          ),
        ),
      ],
    )..listen(widgetDriverProvider, (_, _) {});
  }

  void settle(FakeAsync async, [Duration d = const Duration(seconds: 3)]) {
    async
      ..flushMicrotasks()
      ..elapse(d)
      ..flushMicrotasks();
  }

  test('ready syncs once', () {
    fakeAsync((async) {
      final c = make();
      settle(async);
      expect(source.etags, hasLength(1));
      expect(sink.last.state, WidgetState.oneRoom);
      c.dispose();
    });
  });

  test('a burst becomes one request', () {
    fakeAsync((async) {
      final c = make();
      settle(async, const Duration(seconds: 20));
      for (var i = 0; i < 5; i++) {
        touches.add('own');
        async.elapse(const Duration(milliseconds: 300));
      }
      settle(async);
      expect(source.etags, hasLength(2));
      c.dispose();
    });
  });

  test('requests are at least ten seconds apart', () {
    fakeAsync((async) {
      final c = make();
      // First request at 2 s.
      settle(async);
      expect(source.etags, hasLength(1));
      touches.add('own');
      // Debounce ends at 5 s, too soon: held until 12 s.
      settle(async, const Duration(seconds: 6));
      expect(source.etags, hasLength(1));
      settle(async);
      expect(source.etags, hasLength(2));
      c.dispose();
    });
  });

  test('a rooms change saves titles and syncs', () {
    fakeAsync((async) {
      final c = make();
      settle(async, const Duration(seconds: 20));
      rooms.put([_room('own'), _room('r2', own: false, owner: 'Sora')]);
      settle(async);
      expect(cache.titles, {'r2': 'Sora'});
      expect(source.etags, hasLength(2));
      c.dispose();
    });
  });

  test('a block change syncs', () {
    fakeAsync((async) {
      final c = make();
      settle(async, const Duration(seconds: 20));
      blocks.put([BlockedPerson(userId: 'x', blockedAt: DateTime(2026))]);
      settle(async);
      expect(source.etags, hasLength(2));
      c.dispose();
    });
  });

  test('a live frame syncs', () {
    fakeAsync((async) {
      final c = make();
      settle(async, const Duration(seconds: 20));
      touches.add('own');
      settle(async);
      expect(source.etags, hasLength(2));
      c.dispose();
    });
  });

  test('resume syncs', () {
    fakeAsync((async) {
      final c = make();
      settle(async, const Duration(seconds: 20));
      [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ].forEach(
        TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged,
      );
      settle(async);
      expect(source.etags, hasLength(2));
      c.dispose();
    });
  });

  test('a language change redraws without fetching', () {
    fakeAsync((async) {
      final c = make();
      settle(async, const Duration(seconds: 20));
      final writes = sink.written.length;
      unawaited(c.read(uiLocaleProvider.notifier).set('ko'));
      settle(async);
      expect(source.etags, hasLength(1));
      expect(sink.written.length, writes + 1);
      c.dispose();
    });
  });

  test('logout signs the widget out', () {
    fakeAsync((async) {
      final c = make();
      settle(async);
      session.next = const SessionUnauthenticated();
      settle(async);
      expect(sink.last.state, WidgetState.signedOut);
      expect(cache.raw, isNull);
      c.dispose();
    });
  });

  test('pending deletion signs the widget out', () {
    fakeAsync((async) {
      final c = make();
      settle(async);
      session.next = SessionPendingDeletion(_me, DateTime(2026, 12, 10));
      settle(async);
      expect(sink.last.state, WidgetState.signedOut);
      c.dispose();
    });
  });

  test('onboarding does nothing', () {
    fakeAsync((async) {
      session = FakeSessionController(const SessionNeedsOnboarding(_me));
      final c = make();
      settle(async);
      expect(source.etags, isEmpty);
      expect(sink.written, isEmpty);
      c.dispose();
    });
  });
}
