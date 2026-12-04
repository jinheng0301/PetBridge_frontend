import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/chat_sender.dart';
import 'package:petbridge/features/chat/application/chat_sync.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/application/phrases_provider.dart';
import 'package:petbridge/features/chat/data/chat_database.dart';
import 'package:petbridge/features/chat/data/chat_repository.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';
import 'package:petbridge/features/chat/presentation/widgets/courier_card.dart';
import 'package:petbridge/features/chat/presentation/widgets/notice_card.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';

import '../../helpers/pump_app.dart';
import 'chat_fixtures.dart';
import 'chat_page_harness.dart';

/// [m] as the server answers a polish: done, with [text].
ChatMessage polished(ChatMessage m, String text) => ChatMessage(
  id: m.id,
  conversation: m.conversation,
  senderId: m.senderId,
  senderNickname: m.senderNickname,
  senderPet: m.senderPet,
  mine: false,
  kind: m.kind,
  srcLang: m.srcLang,
  text: m.text,
  polishRequested: m.polishRequested,
  createdAt: m.createdAt,
  delivery: delivery(
    baseText: 'hello',
    polish: PolishStatus.done,
    polishedText: text,
  ),
);

/// A repository whose polish is scripted; lists are counted.
class _Repository implements ChatRepository {
  Future<ChatMessage> Function(String deliveryId)? onPolish;
  final polishCalls = <String>[];
  int listCalls = 0;
  final server = <ChatMessage>[];

  @override
  Future<ChatMessage> polish(String deliveryId) {
    polishCalls.add(deliveryId);
    return onPolish!(deliveryId);
  }

  @override
  Future<ChatPage> list(
    String roomId, {
    Conversation? conversation,
    String? before,
    String? after,
    int limit = 30,
  }) async {
    listCalls++;
    return ChatPage(
      items: server,
      hasMore: false,
      ids: [for (final m in server) m.id],
    );
  }

  @override
  ChatMessage? decode(Map<String, Object?> json) => null;

  @override
  Future<PhraseBook?> phrases(String version) => throw UnimplementedError();

  @override
  Future<ChatMessage> send(OutboxItem item) => throw UnimplementedError();
}

ChatMessage needsPolish({Conversation conversation = kDm}) => theirs(
  1,
  conversation: conversation,
  delivery: delivery(baseText: 'see you at the station'),
);

void main() {
  group('tooShortToPolish', () {
    test('matches the backend rule (TRD 10.3.1)', () {
      for (final s in ['好', 'OK', '谢谢！', '👍👍', 'ok thanks', '네!', '吃屎']) {
        expect(tooShortToPolish(s), isTrue, reason: s);
      }
      for (final s in ['hi', 'weiweiwei', '']) {
        expect(tooShortToPolish(s), isTrue, reason: s);
      }
      for (final s in [
        '明天见吧',
        'see you soon',
        'ありがとう',
        'Ken说Maria 6点会来跟我们会合',
      ]) {
        expect(tooShortToPolish(s), isFalse, reason: s);
      }
    });
  });

  group('canPolish', () {
    test('not offered when the translation is too short to polish', () {
      for (final base in ['hi', '吃屎', 'weiweiwei']) {
        expect(
          canPolish(theirs(1, delivery: delivery(baseText: base))),
          isFalse,
          reason: base,
        );
      }
      expect(
        canPolish(theirs(1, delivery: delivery())),
        isFalse,
        reason: 'no translation text yet',
      );
    });

    test('only their text, translated, not polished yet', () {
      expect(canPolish(needsPolish()), isTrue);
      expect(canPolish(mine(1)), isFalse);
      expect(canPolish(theirs(1)), isFalse, reason: 'no delivery');
      for (final t in [TranslationStatus.pending, TranslationStatus.failed]) {
        expect(
          canPolish(theirs(1, delivery: delivery(translation: t))),
          isFalse,
        );
      }
      for (final p in [
        PolishStatus.pending,
        PolishStatus.done,
        PolishStatus.fallback,
      ]) {
        expect(canPolish(theirs(1, delivery: delivery(polish: p))), isFalse);
      }
      final phrase = ChatMessage(
        id: idAt(1),
        conversation: kDm,
        senderId: kPeer,
        mine: false,
        kind: MessageKind.phrase,
        srcLang: 'ja',
        text: 'hi',
        polishRequested: false,
        createdAt: at(1),
        delivery: delivery(),
      );
      expect(canPolish(phrase), isFalse);
    });
  });

  group('ChatSync.polish', () {
    late ChatDatabase db;
    late ChatStore store;
    late _Repository repo;
    late StreamController<ChatSignal> signals;
    late ChatSync sync;

    setUp(() async {
      db = memoryDatabase();
      store = ChatStore(db);
      repo = _Repository();
      signals = StreamController.broadcast(sync: true);
      sync = ChatSync(
        store: store,
        repository: repo,
        signals: signals.stream,
        clock: () => at(60),
      )..setRooms({kRoom});
      await store.upsert([needsPolish()]);
    });

    tearDown(() async {
      sync.dispose();
      await signals.close();
      await db.close();
    });

    Future<ChatMessage?> stored() async {
      for (final e in await store.watch(kDm).first) {
        if (e is SentEntry) return e.message;
      }
      return null;
    }

    test('the 202 view is merged', () async {
      repo.onPolish = (_) async => polished(needsPolish(), 'Hello there');

      await sync.polish(needsPolish());

      expect(repo.polishCalls, ['d1']);
      expect((await stored())!.delivery!.polishedText, 'Hello there');
      expect((await stored())!.delivery!.polish, PolishStatus.done);
    });

    test('a pending view is merged and no list is fetched', () async {
      repo.onPolish = (_) async => theirs(
        1,
        delivery: delivery(baseText: 'hello', polish: PolishStatus.pending),
      );

      await sync.polish(needsPolish());

      expect((await stored())!.delivery!.polish, PolishStatus.pending);
      expect(repo.listCalls, 0);
    });

    test('message.polished arriving before the response is kept', () async {
      repo.onPolish = (_) async {
        // The event wins the race; the late answer is only "pending".
        await store.upsert([polished(needsPolish(), 'Hello there')]);
        return theirs(
          1,
          delivery: delivery(baseText: 'hello', polish: PolishStatus.pending),
        );
      };

      await sync.polish(needsPolish());

      final d = (await stored())!.delivery!;
      expect(d.polish, PolishStatus.done);
      expect(d.polishedText, 'Hello there');
    });

    for (final code in ['POLISH_NOT_READY', 'DELIVERY_NOT_FOUND']) {
      test('$code reloads the newest page and rethrows', () async {
        repo
          ..onPolish = ((_) async => throw AppFailure(code))
          ..server.add(needsPolish());

        await expectLater(
          sync.polish(needsPolish()),
          throwsA(isA<AppFailure>().having((f) => f.code, 'code', code)),
        );

        expect(repo.listCalls, greaterThan(0));
      });
    }

    test('other failures rethrow without a reload', () async {
      repo.onPolish = (_) async => throw const AppFailure('QUOTA_EXCEEDED');

      await expectLater(
        sync.polish(needsPolish()),
        throwsA(
          isA<AppFailure>().having((f) => f.code, 'code', 'QUOTA_EXCEEDED'),
        ),
      );

      expect(repo.listCalls, 0);
    });

    test('a transport error becomes an AppFailure', () async {
      repo.onPolish = (_) async =>
          throw DioException(requestOptions: RequestOptions());

      await expectLater(sync.polish(needsPolish()), throwsA(isA<AppFailure>()));
    });
  });

  group('card button', () {
    Future<void> pumpCard(
      WidgetTester tester,
      Future<void> Function()? onPolish, {
      ChatMessage? message,
      bool notice = false,
    }) {
      final m = message ?? needsPolish();
      return pumpLocalized(
        tester,
        Scaffold(
          body: notice
              ? NoticeCard(
                  entry: SentEntry(m),
                  name: 'Yuki',
                  mine: false,
                  onPolish: onPolish,
                )
              : CourierCard(message: m, name: 'Yuki', onPolish: onPolish),
        ),
      );
    }

    Finder button() => find.text(en.chat_polish_button);
    Finder textButton() =>
        find.ancestor(of: button(), matching: find.byType(TextButton));

    for (final notice in [false, true]) {
      testWidgets('shown only when it can be used (notice: $notice)', (
        tester,
      ) async {
        await pumpCard(tester, () async {}, notice: notice);
        expect(button(), findsOneWidget);
        expect(tester.getSize(textButton()).height, greaterThanOrEqualTo(48));

        await pumpCard(tester, null, notice: notice);
        expect(button(), findsNothing);

        await pumpCard(
          tester,
          () async {},
          notice: notice,
          message: theirs(
            1,
            delivery: delivery(polish: PolishStatus.done, polishedText: 'x'),
          ),
        );
        expect(button(), findsNothing);
      });
    }

    testWidgets('button calls once while busy', (tester) async {
      final gate = Completer<void>();
      var calls = 0;
      await pumpCard(tester, () {
        calls++;
        return gate.future;
      });

      await tester.tap(button());
      await tester.pump();
      expect(find.text(en.chat_polishing), findsOneWidget);
      await tester.tap(find.text(en.chat_polishing), warnIfMissed: false);
      await tester.pump();
      expect(calls, 1);

      gate.complete();
      await tester.pumpAndSettle();
      expect(button(), findsOneWidget);
    });

    testWidgets('QUOTA_EXCEEDED shows the text for its reason and restores '
        'the button', (tester) async {
      final texts = {
        'daily_quota': en.err_QUOTA_daily,
        'minute_limit': en.err_QUOTA_minute,
        'global_budget': en.err_QUOTA_unavailable,
        'disabled': en.err_QUOTA_unavailable,
      };
      for (final MapEntry(:key, :value) in texts.entries) {
        await pumpCard(
          tester,
          () async =>
              throw AppFailure('QUOTA_EXCEEDED', details: {'reason': key}),
        );
        await tester.tap(button());
        await tester.pumpAndSettle();
        expect(find.text(value), findsOneWidget, reason: key);
        expect(button(), findsOneWidget);
        expect(tester.widget<TextButton>(textButton()).onPressed, isNotNull);
      }
    });

    testWidgets('POLISH_NOT_READY and DELIVERY_NOT_FOUND show the generic '
        'text', (tester) async {
      for (final code in ['POLISH_NOT_READY', 'DELIVERY_NOT_FOUND']) {
        await pumpCard(tester, () async => throw AppFailure(code));
        await tester.tap(button());
        await tester.pumpAndSettle();
        expect(find.text(en.err_UNKNOWN), findsOneWidget, reason: code);
        expect(button(), findsOneWidget);
      }
    });
  });

  group('pages', () {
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

    final pages = {
      'dm': (Routes.dmPath(kRoom, kPeer), kDm),
      'notice': (Routes.noticePath(kRoom), kNotice),
    };

    for (final MapEntry(:key, value: (path, c)) in pages.entries) {
      group(key, () {
        final toggle = find.text(en.chat_polish_toggle);

        Future<void> send(WidgetTester tester, String text) async {
          await tester.enterText(find.byType(TextField), text);
          await tester.pump();
          await tester.tap(find.byIcon(Icons.send));
          await tester.pumpAndSettle();
        }

        testWidgets('the card button polishes through the sync', (
          tester,
        ) async {
          final m = theirs(
            1,
            conversation: c,
            delivery: delivery(baseText: 'see you at the station'),
          );
          h.of(c).current = [SentEntry(m)];
          await h.pump(tester, path);

          await tester.tap(find.text(en.chat_polish_button));
          await tester.pumpAndSettle();

          verify(() => h.sync.polish(any())).called(1);
        });

        testWidgets('a failed polish shows the error', (tester) async {
          when(() => h.sync.polish(any())).thenAnswer(
            (_) async => throw const AppFailure(
              'QUOTA_EXCEEDED',
              details: {'reason': 'daily_quota'},
            ),
          );
          h.of(c).current = [
            SentEntry(
              theirs(
                1,
                conversation: c,
                delivery: delivery(baseText: 'see you at the station'),
              ),
            ),
          ];
          await h.pump(tester, path);

          await tester.tap(find.text(en.chat_polish_button));
          await tester.pumpAndSettle();

          expect(find.text(en.err_QUOTA_daily), findsOneWidget);
          expect(find.text(en.chat_polish_button), findsOneWidget);
        });

        testWidgets('toggle is off by default and is sent as polish', (
          tester,
        ) async {
          await h.pump(tester, path);
          expect(
            tester.getSize(find.byType(FilterChip)).height,
            greaterThanOrEqualTo(48),
            reason: 'tap target',
          );
          expect(
            tester.widget<FilterChip>(find.byType(FilterChip)).selected,
            isFalse,
          );
          await send(tester, 'one');

          await tester.tap(toggle);
          await tester.pump();
          await send(tester, 'two');

          expect(h.sentPolish, [false, true]);
        });

        testWidgets('toggle applies to text only', (tester) async {
          await h.pump(tester, path);
          await tester.tap(toggle);
          await tester.pump();

          await tester.tap(find.byType(ActionChip).first);
          await tester.pumpAndSettle();

          expect(h.sentPhrases, hasLength(1));
          verifyNever(
            () => h.sender.sendText(any(), any(), polish: any(named: 'polish')),
          );
        });

        testWidgets('toggle resets when the page closes', (tester) async {
          await h.pump(tester, path);
          await tester.tap(toggle);
          await tester.pump();

          h.router.go(Routes.homeChat);
          await tester.pumpAndSettle();
          h.router.go(path);
          await tester.pumpAndSettle();
          await send(tester, 'again');

          expect(h.sentPolish, [false]);
        });

        testWidgets('polish_requested false shows chat_polish_used_up', (
          tester,
        ) async {
          await h.pump(tester, path);
          h.notices.add(SendNotice.polishUsedUp);
          await tester.pumpAndSettle();

          expect(find.text(en.chat_polish_used_up), findsOneWidget);
        });
      });
    }

    testWidgets('the toggle is off with the input', (tester) async {
      h.listRooms([
        room([seat(kMe, 1, nickname: 'Aki')]),
      ]);
      await h.pump(tester, Routes.noticePath(kRoom));

      expect(
        tester.widget<FilterChip>(find.byType(FilterChip)).onSelected,
        isNull,
      );
    });
  });
}
