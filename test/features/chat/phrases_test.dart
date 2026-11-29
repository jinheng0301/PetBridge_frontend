import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/network/interceptors/error_map_interceptor.dart';
import 'package:petbridge/features/chat/application/phrases_provider.dart';
import 'package:petbridge/features/chat/data/chat_repository.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';
import 'package:petbridge/features/chat/presentation/widgets/phrase_bar.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';

import '../../core/network/fake_adapter.dart';
import 'chat_fixtures.dart';
import 'chat_page_harness.dart';

const _langs = ['ja', 'ko', 'zh-Hant', 'zh-Hans', 'en'];

PhraseBook _book(String version) => PhraseBook(
  version: version,
  phrases: [
    Phrase(id: 'hello', texts: {for (final l in _langs) l: 'hello $version'}),
  ],
);

class _FakeRepository extends Fake implements ChatRepository {
  final asked = <String>[];

  /// What the server answers: a book, `null` for 304, or an error.
  Object? answer;

  @override
  Future<PhraseBook?> phrases(String version) async {
    asked.add(version);
    return switch (answer) {
      final AppFailure f => throw f,
      final PhraseBook b => b,
      _ => null,
    };
  }
}

ProviderContainer _container({ChatStore? store, ChatRepository? repository}) {
  final container = ProviderContainer(
    overrides: [
      readyUserIdProvider.overrideWithValue(kMe),
      chatStoreProvider.overrideWithValue(store),
      chatRepositoryProvider.overrideWithValue(repository),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

ApiChatRepository _api(int status, [Object? body]) => ApiChatRepository(
  Dio(BaseOptions(baseUrl: 'http://test'))
    ..httpClientAdapter = FakeAdapter(
      (_) async => status == 304
          ? ResponseBody.fromString('', 304)
          : jsonBody(status, body ?? const {}),
    )
    ..interceptors.add(ErrorMapInterceptor()),
  kMe,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled book has 8 phrases in 5 languages', () async {
    final book = await _container().read(phrasesProvider.future);

    expect(book.version, '2');
    expect(book.phrases, hasLength(8));
    for (final p in book.phrases) {
      expect(p.texts.keys, unorderedEquals(_langs), reason: p.id);
      expect(p.texts.values.every((t) => t.isNotEmpty), isTrue);
    }
    expect(book.phrases.first.textFor('ja'), 'おはようございます');
  });

  test('missing language falls back to en', () {
    const p = Phrase(id: 'x', texts: {'en': 'Hi', 'ja': 'やあ'});

    expect(p.textFor('ja'), 'やあ');
    expect(p.textFor('ko'), 'Hi');
    expect(p.textFor(null), 'Hi');
  });

  group('304 and failures keep the current book', () {
    test('the repository maps 304 to null, other failures throw', () async {
      expect(await _api(304).phrases('2'), isNull);
      await expectLater(
        _api(500, {
          'error': {'code': 'INTERNAL', 'message': 'x'},
        }).phrases('2'),
        throwsA(isA<AppFailure>().having((f) => f.code, 'code', 'INTERNAL')),
      );

      final adapter = FakeAdapter(
        (_) async => jsonBody(200, {
          'data': {
            'version': '3',
            'phrases': [
              {
                'id': 'hello',
                'texts': {for (final l in _langs) l: 'hi'},
              },
            ],
          },
        }),
      );
      final fresh = await ApiChatRepository(
        Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = adapter,
        kMe,
      ).phrases('2');
      expect(adapter.seen.single.uri.queryParameters, {'v': '2'});
      expect(fresh!.version, '3');
      expect(fresh.phrases.single.textFor('en'), 'hi');
    });

    for (final (name, answer) in <(String, Object?)>[
      ('304', null),
      ('a failure', const AppFailure(AppFailure.network)),
    ]) {
      test('$name leaves the bundle and the cache alone', () async {
        final db = memoryDatabase();
        addTearDown(db.close);
        final store = ChatStore(db);
        final repo = _FakeRepository()..answer = answer;
        final container = _container(store: store, repository: repo);

        final book = await container.read(phrasesProvider.future);
        await pumpEventQueue();

        expect(book.version, '2');
        expect(repo.asked, ['2']);
        expect(await store.cachedPhrases(), isNull);
        expect((await container.read(phrasesProvider.future)).version, '2');
      });
    }
  });

  test('200 replaces and is kept across restarts', () async {
    final db = memoryDatabase();
    addTearDown(db.close);
    final store = ChatStore(db);
    final repo = _FakeRepository()..answer = _book('3');
    final first = _container(store: store, repository: repo);

    expect((await first.read(phrasesProvider.future)).version, '2');
    await pumpEventQueue();
    final replaced = await first.read(phrasesProvider.future);

    expect(replaced.version, '3');
    expect(repo.asked, ['2'], reason: 'once per run');

    // A restart without a connection: the cache is shown and asked by.
    final offline = _FakeRepository()..answer = const AppFailure('NETWORK');
    final second = _container(store: store, repository: offline);
    final book = await second.read(phrasesProvider.future);
    await pumpEventQueue();

    expect(book.version, '3');
    expect(book.phrases.single.textFor('en'), 'hello 3');
    expect(offline.asked, ['3']);
  });

  test('broken cached json falls back to the bundle', () async {
    final db = memoryDatabase();
    addTearDown(db.close);
    final store = ChatStore(db);
    for (final bad in ['not json', '{"version":"9","phrases":[]}', '[1]']) {
      await store.savePhrases('9', bad);
      final book = await _container(store: store).read(phrasesProvider.future);
      expect(book.version, '2', reason: bad);
      expect(book.phrases, hasLength(8));
    }
  });

  group('the bar', () {
    late ChatPageHarness h;

    final members = [
      seat(kMe, 1, nickname: 'Aki'),
      seat(kPeer, 2, nickname: 'Yuki'),
    ];

    setUp(() {
      h = ChatPageHarness()
        ..setUp()
        ..listRooms([room(members)]);
    });
    tearDown(() => h.tearDown());

    testWidgets('tap sends phrase_id without text', (tester) async {
      await h.pump(tester, Routes.dmPath(kRoom, kPeer), nativeLang: 'ja');

      await tester.tap(find.text('おはようございます'));
      await tester.pump();

      // The id goes to the server; the text is only what is shown meanwhile.
      expect(h.sentPhrases, [(kDm, 'good_morning', 'おはようございます')]);
      expect(h.sent, isEmpty);
    });

    testWidgets('a second tap within 500 ms is ignored', (tester) async {
      await h.pump(tester, Routes.dmPath(kRoom, kPeer));

      await tester.tap(find.text('Good morning'));
      h.now = h.now.add(const Duration(milliseconds: 300));
      await tester.tap(find.text('Thank you'));
      await tester.pump();
      expect(h.sentPhrases, hasLength(1));

      h.now = h.now.add(const Duration(milliseconds: 500));
      await tester.tap(find.text('Thank you'));
      await tester.pump();
      expect(h.sentPhrases, hasLength(2));
    });

    testWidgets('a missing language shows en', (tester) async {
      await h.pump(tester, Routes.dmPath(kRoom, kPeer));

      expect(find.text('Good morning'), findsOneWidget);
    });

    testWidgets('it works on the notice board too', (tester) async {
      await h.pump(tester, Routes.noticePath(kRoom), nativeLang: 'zh-Hant');

      await tester.tap(find.text('晚安'));
      await tester.pump();

      expect(h.sentPhrases, [(kNotice, 'good_night', '晚安')]);
    });

    testWidgets('it is off when the input bar is', (tester) async {
      h.listRooms([
        room([seat(kMe, 1, nickname: 'Aki')]),
      ]);
      await h.pump(tester, Routes.noticePath(kRoom));

      await tester.tap(find.text('Good morning'), warnIfMissed: false);
      await tester.pump();

      expect(h.sentPhrases, isEmpty);
      expect(
        tester.widget<ActionChip>(find.byType(ActionChip).first).onPressed,
        isNull,
      );
    });

    testWidgets('a failure is shown like the input bar does', (tester) async {
      await h.pump(tester, Routes.dmPath(kRoom, kPeer));
      when(() => h.sender.sendPhrase(any(), any(), any()))
          .thenThrow(const AppFailure(AppFailure.network));

      await tester.tap(find.text('Thank you'));
      await tester.pump();

      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('chips can be tapped (48) and say their text', (tester) async {
      await h.pump(tester, Routes.dmPath(kRoom, kPeer));
      final handle = tester.ensureSemantics();

      expect(
        tester.getSize(find.byType(PhraseBar)).height,
        greaterThanOrEqualTo(48),
      );
      expect(
        tester.getSize(find.byType(ActionChip).first).height,
        greaterThanOrEqualTo(48),
      );
      expect(find.bySemanticsLabel('Good morning'), findsOneWidget);
      handle.dispose();
    });
  });
}
