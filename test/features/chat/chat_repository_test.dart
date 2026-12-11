import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/network/dio_client.dart';
import 'package:petbridge/core/network/interceptors/error_map_interceptor.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/data/chat_repository.dart';

import '../../core/network/fake_adapter.dart';
import '../../helpers/fakes.dart';
import 'chat_fixtures.dart';

ApiChatRepository _repo(FakeAdapter adapter) => ApiChatRepository(
  Dio(BaseOptions(baseUrl: 'http://test'))
    ..httpClientAdapter = adapter
    ..interceptors.add(ErrorMapInterceptor()),
  kMe,
);

FakeAdapter _page(List<Object?> items, {bool hasMore = false}) => FakeAdapter(
  (_) async => jsonBody(200, {
    'data': {'items': items, 'has_more': hasMore},
  }),
);

FakeAdapter _accepts(ChatMessage m) =>
    FakeAdapter((_) async => jsonBody(202, {'data': messageJson(m)}));

Object? _body(FakeAdapter adapter) => adapter.seen.single.data;

Matcher _failure(String code, {Map<String, Object?>? details}) {
  final matcher = isA<AppFailure>().having((f) => f.code, 'code', code);
  return throwsA(
    details == null
        ? matcher
        : matcher.having((f) => f.details, 'details', details),
  );
}

void main() {
  group('list', () {
    test('of the notice board sends scope', () async {
      final adapter = _page([]);

      await _repo(adapter).list(kRoom, conversation: kNotice);

      final uri = adapter.seen.single.uri;
      expect(uri.path, '/api/v1/rooms/r1/messages');
      expect(uri.queryParameters, {'limit': '30', 'scope': 'room'});
    });

    test('of a dm sends peer_id', () async {
      final adapter = _page([]);

      await _repo(adapter).list(kRoom, conversation: kDm, before: idAt(3));

      expect(adapter.seen.single.uri.queryParameters, {
        'limit': '30',
        'peer_id': kPeer,
        'before': idAt(3),
      });
    });

    test('without a conversation sends neither', () async {
      final adapter = _page([]);

      await _repo(adapter).list(kRoom, after: idAt(1), limit: 100);

      expect(adapter.seen.single.uri.queryParameters, {
        'limit': '100',
        'after': idAt(1),
      });
    });

    test('maps a page in server order', () async {
      final adapter = _page([
        messageJson(theirs(1)),
        messageJson(mine(2, clientMsgId: 'c1')),
      ], hasMore: true);

      final page = await _repo(adapter).list(kRoom);

      expect(page.hasMore, isTrue);
      expect(page.items.map((m) => m.id), [idAt(1), idAt(2)]);
      expect(page.ids, [idAt(1), idAt(2)]);
    });

    test('leaves out items it cannot decode but keeps their ids', () async {
      final adapter = _page([
        messageJson(theirs(1)),
        {...messageJson(theirs(2)), 'kind': 'sticker'},
        {...messageJson(theirs(3)), 'room_id': 'r2'},
        'nonsense',
        {'text': 'no id'},
        {'id': 'not-a-uuid'},
      ]);

      final page = await _repo(adapter).list(kRoom);

      expect(page.items.map((m) => m.id), [idAt(1)]);
      expect(page.ids, [idAt(1), idAt(2), idAt(3)]);
    });

    test('of something that is not a page fails', () async {
      final adapter = FakeAdapter((_) async => jsonBody(200, {'data': 1}));

      await expectLater(
        _repo(adapter).list(kRoom),
        _failure(AppFailure.unknown),
      );
    });

    test('errors become AppFailure', () async {
      final adapter = FakeAdapter(
        (_) async => jsonBody(404, {
          'error': {
            'code': 'ROOM_NOT_FOUND',
            'message': 'x',
            'request_id': 'r',
          },
        }),
      );

      await expectLater(_repo(adapter).list(kRoom), _failure('ROOM_NOT_FOUND'));
    });
  });

  group('send', () {
    test('a dm names its receiver', () async {
      final sent = mine(1, clientMsgId: 'c1');
      final adapter = _accepts(sent);

      final m = await _repo(adapter).send(unsent('c1'));

      final request = adapter.seen.single;
      expect(request.method, 'POST');
      expect(request.uri.path, '/api/v1/rooms/r1/messages');
      expect(_body(adapter), {
        'client_msg_id': 'c1',
        'kind': 'text',
        'text': 'hello',
        'scope': 'dm',
        'to_user_id': kPeer,
        'polish': false,
      });
      expect(m.id, sent.id);
      expect(m.mine, isTrue);
      expect(m.clientMsgId, 'c1');
      expect(m.conversation, kDm);
    });

    test('a notice has no receiver', () async {
      final adapter = _accepts(
        mine(1, conversation: kNotice, clientMsgId: 'c1'),
      );

      final m = await _repo(adapter).send(unsent('c1', conversation: kNotice));

      expect(_body(adapter), {
        'client_msg_id': 'c1',
        'kind': 'text',
        'text': 'hello',
        'scope': 'room',
        'polish': false,
      });
      expect(m.conversation, kNotice);
    });

    test('a phrase has no text and no polish', () async {
      final adapter = _accepts(mine(1, clientMsgId: 'c1'));

      await _repo(adapter).send(
        OutboxItem(
          clientMsgId: 'c1',
          conversation: kNotice,
          kind: MessageKind.phrase,
          text: 'Good morning',
          phraseId: 'good_morning',
          polish: true,
          createdAt: at(0),
          state: OutboxState.queued,
          attempts: 0,
        ),
      );

      expect(_body(adapter), {
        'client_msg_id': 'c1',
        'kind': 'phrase',
        'phrase_id': 'good_morning',
        'scope': 'room',
        'polish': false,
      });
    });

    test('text asks for polish', () async {
      final adapter = _accepts(mine(1, clientMsgId: 'c1'));

      await _repo(adapter).send(
        OutboxItem(
          clientMsgId: 'c1',
          conversation: kDm,
          kind: MessageKind.text,
          text: 'hello',
          polish: true,
          createdAt: at(0),
          state: OutboxState.queued,
          attempts: 0,
        ),
      );

      expect(_body(adapter), containsPair('polish', true));
    });

    test('429 notice_daily keeps its reason and wait', () async {
      final adapter = FakeAdapter(
        (_) async => ResponseBody.fromString(
          jsonEncode({
            'error': {
              'code': 'RATE_LIMITED',
              'message': 'x',
              'request_id': 'r',
              'details': {'reason': 'notice_daily'},
            },
          }),
          429,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
            'retry-after': ['3600'],
          },
        ),
      );

      await expectLater(
        _repo(adapter).send(unsent('c1', conversation: kNotice)),
        _failure(
          'RATE_LIMITED',
          details: {'reason': 'notice_daily', 'retry_after_seconds': 3600},
        ),
      );
    });

    test('422 becomes AppFailure', () async {
      final adapter = FakeAdapter(
        (_) async => jsonBody(422, {
          'error': {
            'code': 'CONTENT_BLOCKED',
            'message': 'x',
            'request_id': 'r',
          },
        }),
      );

      await expectLater(
        _repo(adapter).send(unsent('c1')),
        _failure('CONTENT_BLOCKED'),
      );
    });

    test('an answer it cannot decode fails', () async {
      final adapter = FakeAdapter(
        (_) async => jsonBody(202, {
          'data': {...messageJson(mine(1)), 'to_user_id': null},
        }),
      );

      await expectLater(
        _repo(adapter).send(unsent('c1')),
        _failure(AppFailure.unknown),
      );
    });
  });

  group('polish', () {
    test('posts to the delivery', () async {
      final adapter = _accepts(
        theirs(
          1,
          delivery: delivery(baseText: 'hey', polish: PolishStatus.pending),
        ),
      );

      final m = await _repo(adapter).polish('d1');

      final request = adapter.seen.single;
      expect(request.method, 'POST');
      expect(request.uri.path, '/api/v1/deliveries/d1/polish');
      expect(m.delivery?.polish, PolishStatus.pending);
    });

    test('errors become AppFailure', () async {
      final adapter = FakeAdapter(
        (_) async => jsonBody(429, {
          'error': {
            'code': 'QUOTA_EXCEEDED',
            'message': 'x',
            'request_id': 'r',
            'details': {'reason': 'daily_quota'},
          },
        }),
      );

      await expectLater(
        _repo(adapter).polish('d1'),
        _failure('QUOTA_EXCEEDED', details: {'reason': 'daily_quota'}),
      );
    });
  });

  group('decode', () {
    final repo = _repo(_page([]));

    test("maps someone else's message", () {
      final m = repo.decode(
        messageJson(
          theirs(
            1,
            delivery: delivery(
              baseText: 'hey',
              polish: PolishStatus.fallback,
              polishedText: 'hey!',
            ),
          ),
        ),
      )!;

      expect(m.id, idAt(1));
      expect(m.conversation, kDm);
      expect(m.senderId, kPeer);
      expect(m.senderNickname, 'Yuki');
      expect(m.senderPet, 'fox');
      expect(m.mine, isFalse);
      expect(m.kind, MessageKind.text);
      expect(m.srcLang, 'ja');
      expect(m.text, 'hi');
      expect(m.clientMsgId, isNull);
      expect(m.polishRequested, isFalse);
      expect(m.createdAt, at(1));
      expect(m.delivery!.id, 'd1');
      expect(m.delivery!.targetLang, 'en');
      expect(m.delivery!.baseText, 'hey');
      expect(m.delivery!.translation, TranslationStatus.done);
      expect(m.delivery!.polish, PolishStatus.fallback);
      expect(m.delivery!.polishedText, 'hey!');
    });

    test('puts a dm with the one who is not the user', () {
      expect(repo.decode(messageJson(theirs(1)))!.conversation, kDm);
      final own = repo.decode(messageJson(mine(1)))!;
      expect(own.conversation, kDm);
      expect(own.mine, isTrue);
    });

    test('puts a room message on the notice board', () {
      final m = repo.decode(messageJson(theirs(1, conversation: kNotice)))!;
      expect(m.conversation, kNotice);
      expect(m.mine, isFalse);
    });

    test('returns null for what it cannot use', () {
      final good = messageJson(theirs(1, delivery: delivery()));
      Map<String, Object?> withDelivery(String key, Object? value) => {
        ...good,
        'delivery': {...good['delivery']! as Map<String, Object?>, key: value},
      };

      final bad = <String, Map<String, Object?>>{
        'empty': {},
        // parent_id is optional: without it a message is top-level.
        for (final key in good.keys)
          if (key != 'parent_id') 'no $key': {...good}..remove(key),
        'unknown kind': {...good, 'kind': 'sticker'},
        'unknown scope': {...good, 'scope': 'group'},
        'unknown language': {...good, 'src_lang': 'xx'},
        'unknown translation': withDelivery('translation_status', 'queued'),
        'unknown polish': withDelivery('polish_status', 'queued'),
        'wrong type': {...good, 'text': 1},
        'bad time': {...good, 'created_at': 'yesterday'},
        'not a uuid': {...good, 'id': 'abc'},
        'not a v7 uuid': {
          ...good,
          'id': '6f1c2a9e-3b7d-4c1e-9a2f-1d2e3f4a5b6c',
        },
        'dm without receiver': {...good, 'to_user_id': null},
        'dm of other people': {...good, 'to_user_id': 'someone'},
        'dm to oneself': {
          ...good,
          'sender': {'user_id': kMe, 'nickname': null, 'pet_type': null},
        },
      };
      for (final MapEntry(key: name, value: json) in bad.entries) {
        expect(repo.decode(json), isNull, reason: name);
      }
      expect(repo.decode(good), isNotNull);
    });

    test('a message without parent_id is not a reply', () {
      final json = messageJson(theirs(1, conversation: kNotice))
        ..remove('parent_id');
      expect(repo.decode(json)!.conversation, kNotice);
    });
  });

  test('the provider works for the ready user only', () {
    final session = FakeSessionController(const SessionUnauthenticated());
    final c = ProviderContainer.test(
      overrides: [
        sessionControllerProvider.overrideWith(() => session),
        dioProvider.overrideWithValue(Dio()),
      ],
    );
    expect(c.read(chatRepositoryProvider), isNull);

    session.current = const SessionReady(Me(id: kPeer, onboarded: true));

    // The peer's own view of the message.
    final m = c.read(chatRepositoryProvider)!.decode(messageJson(theirs(1)))!;
    expect(m.mine, isTrue);
    expect(m.conversation, const DmConversation(kRoom, kMe));
  });
}
