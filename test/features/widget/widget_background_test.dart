import 'dart:async';
import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/network/interceptors/auth_interceptor.dart';
import 'package:petbridge/core/storage/secure_store.dart';
import 'package:petbridge/features/widget/application/widget_sync.dart';
import 'package:petbridge/features/widget/background/widget_background.dart';
import 'package:petbridge/features/widget/data/widget_snapshot_source.dart';

import '../../core/realtime/fake_transport.dart' show fakeJwt;
import '../../helpers/fakes.dart';
import 'fake_widget_io.dart';

final now = DateTime.utc(2026, 12, 7, 12);

String tokenFor(Duration left) =>
    fakeJwt({'exp': now.add(left).millisecondsSinceEpoch ~/ 1000});

void main() {
  late MemorySecureStore store;
  late FakeWidgetSource source;
  late FakeWidgetSink sink;
  late List<Dio> dios;

  setUp(() {
    store = MemorySecureStore(
      TokenPair(access: tokenFor(const Duration(minutes: 10)), refresh: 'r'),
    );
    source = FakeWidgetSource();
    sink = FakeWidgetSink();
    dios = [];
  });

  WidgetSync syncFor(Dio dio, Future<bool> Function() stillSignedIn) {
    dios.add(dio);
    return WidgetSync(
      source: source,
      cache: FakeWidgetCache(),
      sink: sink,
      privacy: () async => false,
      l10n: () => lookupAppLocalizations(const Locale('en')),
      localeTag: () => 'en',
      now: () => now,
      stillSignedIn: stillSignedIn,
    );
  }

  Future<void> run([
    Map<String, dynamic> data = const {'type': 'widget.refresh'},
  ]) =>
      handleWidgetRefresh(data: data, store: store, syncFor: syncFor, now: now);

  test('ignores other types', () async {
    await run({'type': 'message', 'room_id': 'r1'});
    await run({});
    expect(dios, isEmpty);
  });

  test('no tokens, no request', () async {
    store.tokens = null;
    await run();
    expect(dios, isEmpty);
    expect(sink.written, isEmpty);
  });

  test('an expiring token, no request', () async {
    store.tokens = TokenPair(
      access: tokenFor(const Duration(seconds: 59)),
      refresh: 'r',
    );
    await run();
    expect(dios, isEmpty);
  });

  test('a token without exp, no request', () async {
    store.tokens = const TokenPair(access: 'not-a-jwt', refresh: 'r');
    await run();
    expect(dios, isEmpty);
  });

  test('a valid token syncs with a bearer and no refresh', () async {
    final access = tokenFor(const Duration(seconds: 61));
    store.tokens = TokenPair(access: access, refresh: 'r');
    await run();
    expect(source.etags, hasLength(1));
    final dio = dios.single;
    expect(dio.options.headers['Authorization'], 'Bearer $access');
    expect(dio.interceptors.whereType<AuthInterceptor>(), isEmpty);
    expect(sink.written, hasLength(1));
  });

  test('unauthorized does not refresh or clear', () async {
    source.next = () async =>
        throw const AppFailure('UNAUTHORIZED', status: 401);
    final before = store.tokens;
    await run();
    expect(store.tokens, same(before));
    expect(store.clearCount, 0);
    expect(sink.written, isEmpty);
  });

  test('signed out while fetching writes nothing', () async {
    final gate = Completer<SnapshotResult>();
    source.next = () => gate.future;
    final pending = run();
    await pumpEventQueue();
    store.tokens = null;
    gate.complete(fresh());
    await pending;
    expect(sink.written, isEmpty);
  });

  test('forbidden keeps the widget', () async {
    source.next = () async =>
        throw const AppFailure('ACCOUNT_PENDING_DELETION', status: 403);
    await run();
    expect(sink.written, isEmpty);
  });

  group('backgroundLocale', () {
    test('uses the stored UI language', () async {
      final prefs = stubPrefs('ko');
      expect(
        await backgroundLocale(prefs, const Locale('fr')),
        const Locale('ko'),
      );
    });

    test('missing UI locale falls back to the system, then en', () async {
      expect(
        await backgroundLocale(stubPrefs(), const Locale('ja', 'JP')),
        const Locale('ja'),
      );
      expect(
        await backgroundLocale(stubPrefs(), const Locale('fr')),
        const Locale('en'),
      );
    });
  });
}
