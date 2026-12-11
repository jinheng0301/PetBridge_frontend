import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/data/chat_database.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';

import 'chat_fixtures.dart';

void main() {
  late ChatDatabase db;
  late ChatStore store;

  setUp(() {
    db = memoryDatabase();
    store = ChatStore(db, clock: () => at(60));
  });

  tearDown(() => db.close());

  final notice = idAt(1);
  final under = ReplyConversation(kRoom, notice);

  test('a reply conversation round-trips through its key', () {
    expect(Conversation.of(kRoom, under.key), under);
    expect(under.key, 'reply:$notice');
    expect(under.parentId, notice);
    expect(Conversation.of(kRoom, 'room'), kNotice);
  });

  test('notice watch excludes replies', () async {
    await store.upsert([
      theirs(1, conversation: kNotice),
      theirs(2, conversation: under),
      mine(3, conversation: under),
    ]);
    final entries = await store.watch(kNotice).first;
    expect(entries, hasLength(1));
    expect(await store.watch(under).first, hasLength(2));
  });

  test('watchUnread does not count replies', () async {
    await store.upsert([
      theirs(1, conversation: kNotice),
      theirs(2, conversation: under),
      theirs(3, conversation: under),
    ]);
    expect(await store.watchUnread(kRoom).first, {'room': 1});
  });

  test('watchLast ignores replies', () async {
    await store.upsert([
      theirs(1, conversation: kNotice),
      theirs(2, conversation: under),
    ]);
    final last = await store.watchLast(kRoom).first;
    expect(
      {for (final e in last.entries) e.key: e.value.id},
      {'room': idAt(1)},
    );
  });

  test('reply summary counts and keeps the latest two, oldest first', () async {
    final other = ReplyConversation(kRoom, idAt(5));
    await store.upsert([
      theirs(1, conversation: kNotice),
      theirs(2, conversation: under),
      mine(3, conversation: under),
      theirs(4, conversation: under),
      theirs(6, conversation: other),
      theirs(7, conversation: const ReplyConversation('r2', 'x')),
    ]);
    final s = await store.watchReplySummary(kRoom).first;
    expect(s.keys.toSet(), {notice, idAt(5)});
    expect(s[notice]!.count, 3);
    expect([for (final m in s[notice]!.latest) m.id], [idAt(3), idAt(4)]);
    expect(s[idAt(5)]!.count, 1);
  });
}
