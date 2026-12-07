import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/network/interceptors/error_map_interceptor.dart';
import 'package:petbridge/features/onboarding/application/locale_resolver.dart';
import 'package:petbridge/features/widget/application/widget_sync.dart';
import 'package:petbridge/features/widget/data/widget_snapshot_source.dart';
import 'package:petbridge/features/widget/domain/widget_view.dart';

import '../../core/network/fake_adapter.dart';
import 'fake_widget_io.dart';

final AppLocalizations zh = lookupAppLocalizations(localeFromTag('zh-Hans'));

void main() {
  group('WidgetSnapshotSource', () {
    Dio dioWith(FakeAdapter adapter) =>
        Dio(BaseOptions(baseUrl: 'http://api.test'))
          ..httpClientAdapter = adapter
          ..interceptors.add(ErrorMapInterceptor());

    test('sends If-None-Match and reads the ETag', () async {
      final adapter = FakeAdapter(
        (_) async => ResponseBody.fromString(
          jsonEncode({'data': snapshotJson()}),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
            'etag': ['W/"e2"'],
          },
        ),
      );
      final result = await WidgetSnapshotSource(dioWith(adapter))
          .fetch(etag: 'W/"e1"');
      expect(adapter.seen.single.path, '/api/v1/widget/snapshot');
      expect(adapter.seen.single.headers['If-None-Match'], 'W/"e1"');
      final fresh = result as SnapshotFresh;
      expect(fresh.etag, 'W/"e2"');
      expect(fresh.snapshot.rooms.single.roomId, 'r1');
      expect(jsonDecode(fresh.raw), snapshotJson());
    });

    test('no etag sends no If-None-Match', () async {
      final adapter = FakeAdapter(
        (_) async => jsonBody(200, {'data': snapshotJson()}),
      );
      await WidgetSnapshotSource(dioWith(adapter)).fetch();
      expect(adapter.seen.single.headers.containsKey('If-None-Match'), isFalse);
    });

    test('304 is unchanged', () async {
      final adapter = FakeAdapter(
        (_) async => ResponseBody.fromString('', 304),
      );
      final result = await WidgetSnapshotSource(dioWith(adapter))
          .fetch(etag: 'W/"e1"');
      expect(result, isA<SnapshotUnchanged>());
    });

    test('401 throws a failure', () async {
      final adapter = FakeAdapter(
        (_) async => jsonBody(401, {
          'error': {'code': 'UNAUTHORIZED', 'message': 'no'},
        }),
      );
      await expectLater(
        WidgetSnapshotSource(dioWith(adapter)).fetch(),
        throwsA(isA<AppFailure>().having((f) => f.status, 'status', 401)),
      );
    });
  });

  group('WidgetSync', () {
    late FakeWidgetSource source;
    late FakeWidgetCache cache;
    late FakeWidgetSink sink;
    late bool privacy;
    late DateTime now;
    late WidgetSync sync;

    setUp(() {
      source = FakeWidgetSource();
      cache = FakeWidgetCache();
      sink = FakeWidgetSink();
      privacy = false;
      now = DateTime(2026, 12, 7, 19, 2);
      sync = WidgetSync(
        source: source,
        cache: cache,
        sink: sink,
        privacy: () async => privacy,
        l10n: () => zh,
        localeTag: () => 'zh-Hans',
        now: () => now,
      );
    });

    test('fresh fetch writes the view and saves the etag', () async {
      await sync.sync();
      expect(cache.tag, 'W/"e1"');
      expect(cache.raw, isNotNull);
      expect(cache.at, now);
      expect(sink.last.state, WidgetState.oneRoom);
      expect(sink.last.rooms.single.members.single.name, 'Mika');
      expect(sink.last.updated, '19:02 更新');
    });

    test('unchanged updates the time only', () async {
      await sync.sync();
      now = DateTime(2026, 12, 7, 19, 30);
      source.next = () async => const SnapshotUnchanged();
      await sync.sync();
      expect(source.etags.last, 'W/"e1"');
      expect(cache.tag, 'W/"e1"');
      expect(sink.last.updated, '19:30 更新');
      expect(sink.last.rooms.single.members.single.name, 'Mika');
    });

    test('a failure writes nothing', () async {
      source.next = () async => throw const AppFailure('INTERNAL', status: 500);
      await sync.sync();
      expect(sink.written, isEmpty);
      expect(cache.raw, isNull);
    });

    test('rerender without a cache writes nothing', () async {
      await sync.rerender();
      expect(sink.written, isEmpty);
    });

    test('rerender uses the current privacy', () async {
      await sync.sync();
      privacy = true;
      await sync.rerender();
      expect(source.etags, hasLength(1));
      expect(sink.last.rooms.single.members.single.name, '搭子');
    });

    test('privacy toggled during a fetch wins', () async {
      final gate = Completer<SnapshotResult>();
      source.next = () => gate.future;
      final pending = sync.sync();
      privacy = true;
      await sync.rerender();
      gate.complete(fresh());
      await pending;
      expect(sink.last.rooms.single.letter, '收到一封信');
      expect(jsonEncode(sink.last.toJson()), isNot(contains('Mika')));
    });

    test('a fetch that ends after sign-out writes nothing', () async {
      await sync.sync();
      final gate = Completer<SnapshotResult>();
      source.next = () => gate.future;
      final pending = sync.sync();
      await sync.signOut();
      gate.complete(fresh(nickname: 'Late', etag: 'W/"old"'));
      await pending;
      expect(sink.last.state, WidgetState.signedOut);
      expect(cache.raw, isNull);
      expect(cache.tag, isNull);
    });

    test('a privacy redraw waits for a write already under way', () async {
      final held = sink.hold = Completer<void>();
      final first = sync.sync();
      await pumpEventQueue();
      expect(sink.waiting, 1, reason: 'the fetch is writing a named view');
      privacy = true;
      final redraw = sync.rerender();
      await pumpEventQueue();
      held.complete();
      await Future.wait([first, redraw]);
      expect(sink.last.rooms.single.members.single.name, '搭子');
    });

    test('an older fetch never overwrites a newer one', () async {
      final slow = Completer<SnapshotResult>();
      source.next = () => slow.future;
      final older = sync.sync();
      await pumpEventQueue();
      expect(source.etags, hasLength(1), reason: 'the older fetch started');
      source.next = () async => fresh(nickname: 'New', etag: 'W/"new"');
      await sync.sync();
      slow.complete(fresh(nickname: 'Old', etag: 'W/"old"'));
      await older;
      expect(cache.tag, 'W/"new"');
      expect(sink.last.rooms.single.members.single.name, 'New');
    });

    test('sign out clears the cache and the etag', () async {
      cache.titles = {'r9': 'Sora'};
      await sync.sync();
      await sync.signOut();
      expect(cache.raw, isNull);
      expect(cache.tag, isNull);
      expect(cache.titles, isEmpty);
      expect(sink.last.state, WidgetState.signedOut);
    });

    test("a new user's first fetch has no etag", () async {
      await sync.sync();
      await sync.signOut();
      await sync.sync();
      expect(source.etags, [null, null]);
    });
  });
}
