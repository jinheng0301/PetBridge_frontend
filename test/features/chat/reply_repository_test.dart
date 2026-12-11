import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/network/interceptors/error_map_interceptor.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/data/chat_repository.dart';

import '../../core/network/fake_adapter.dart';
import 'chat_fixtures.dart';

ApiChatRepository _repo(FakeAdapter adapter) => ApiChatRepository(
  Dio(BaseOptions(baseUrl: 'http://test'))
    ..httpClientAdapter = adapter
    ..interceptors.add(ErrorMapInterceptor()),
  kMe,
);

void main() {
  final under = ReplyConversation(kRoom, idAt(1));

  test('decode reads parent_id', () {
    final repo = _repo(FakeAdapter((_) async => jsonBody(200, {})));
    final m = repo.decode(messageJson(theirs(2, conversation: under)))!;
    expect(m.conversation, under);
    expect(
      repo.decode(messageJson(theirs(3, conversation: kNotice)))!.conversation,
      kNotice,
    );
  });

  test('a reply sends parent_id and never asks for polish', () async {
    final adapter = FakeAdapter(
      (_) async => jsonBody(202, {
        'data': messageJson(mine(2, conversation: under, clientMsgId: 'c1')),
      }),
    );
    final item = OutboxItem(
      clientMsgId: 'c1',
      conversation: under,
      kind: MessageKind.text,
      text: 'yes',
      polish: true,
      createdAt: at(2),
      state: OutboxState.queued,
      attempts: 0,
    );
    final m = await _repo(adapter).send(item);
    expect(adapter.seen.single.data, {
      'client_msg_id': 'c1',
      'kind': 'text',
      'text': 'yes',
      'scope': 'room',
      'parent_id': idAt(1),
      'polish': false,
    });
    expect(m.conversation, under);
  });

  test('listing a reply conversation reads its replies', () async {
    final adapter = FakeAdapter(
      (_) async => jsonBody(200, {
        'data': {
          'items': [messageJson(theirs(2, conversation: under))],
          'has_more': false,
        },
      }),
    );
    final page = await _repo(adapter)
        .list(kRoom, conversation: under, before: idAt(9));
    final req = adapter.seen.single;
    expect(req.path, '/api/v1/rooms/$kRoom/messages/${idAt(1)}/replies');
    expect(req.queryParameters, {'limit': 30, 'before': idAt(9)});
    expect(page.items.single.conversation, under);
  });
}
