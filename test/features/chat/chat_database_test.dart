import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/data/chat_database.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';

import 'chat_fixtures.dart';

void main() {
  late Directory support;
  late ChatDatabases databases;

  setUp(() async {
    support = await Directory.systemTemp.createTemp('petbridge_chat');
    databases = ChatDatabases(supportDirectory: () async => support);
  });

  tearDown(() async {
    await databases.close('alice');
    await databases.close('bob');
    await support.delete(recursive: true);
  });

  File file(String userId, [String suffix = '']) =>
      File('${support.path}/chat/$userId.sqlite$suffix');

  Future<int> count(ChatDatabase db) async =>
      (await ChatStore(db).watch(kDm).first).length;

  test("users do not see each other's rows", () async {
    await ChatStore(databases.open('alice')).upsert([theirs(1)]);
    expect(await count(databases.open('bob')), 0);
    expect(await count(databases.open('alice')), 1);
    expect(file('alice').existsSync(), isTrue);
    expect(file('bob').existsSync(), isTrue);
  });

  test('open hands out one instance until it is closed', () async {
    final db = databases.open('alice');
    expect(databases.open('alice'), same(db));
    await databases.close('alice');
    expect(db.isClosed, isTrue);
    expect(databases.open('alice'), isNot(same(db)));
  });

  test('rows survive closing and reopening', () async {
    await ChatStore(databases.open('alice')).upsert([theirs(1)]);
    // Not awaited: the new instance waits for the old one by itself.
    final closing = databases.close('alice');
    expect(await count(databases.open('alice')), 1);
    await closing;
  });

  test('delete removes all files', () async {
    final db = databases.open('alice');
    await ChatStore(db).upsert([theirs(1)]);
    await ChatStore(databases.open('bob')).upsert([theirs(1)]);
    for (final suffix in ['-wal', '-shm', '-journal']) {
      file('alice', suffix).writeAsStringSync('x');
    }

    await databases.delete('alice');

    expect(db.isClosed, isTrue);
    for (final suffix in ['', '-wal', '-shm', '-journal']) {
      expect(file('alice', suffix).existsSync(), isFalse, reason: suffix);
    }
    expect(await count(databases.open('bob')), 1);
  });

  test('delete works when the database is not open', () async {
    await databases.delete('alice');
    await ChatStore(databases.open('alice')).upsert([theirs(1)]);
    await databases.close('alice');

    await ChatDatabases(supportDirectory: () async => support).delete('alice');
    expect(file('alice').existsSync(), isFalse);
  });

  test('delete while opening leaves nothing behind', () async {
    final write = ChatStore(databases.open('alice')).upsert([theirs(1)]);
    await databases.delete('alice');
    await write;
    expect(file('alice').existsSync(), isFalse);
  });

  /// Queues 20 writes of 10 messages; the ids run from 0 to [queued] - 1.
  /// Enough to have writes in flight at every delay below.
  const queued = 200;
  Future<void> queueWrites(ChatStore store) => Future.wait([
    for (var i = 0; i < queued; i += 10)
      store.upsert([for (var j = i; j < i + 10; j++) theirs(j)]),
  ]);

  // Each test spawns real database isolates. Alone they take one or two
  // seconds; next to the rest of the suite on a busy machine, 30 s was seen
  // to run out. A hang still fails, just later.
  const busy = Timeout(Duration(minutes: 2));

  // The close lands at a different point of the writes each time.
  const delays = [0, 1, 2, 5, 10, 20, 40];

  for (final ms in delays) {
    test('delete removes the files under load (after $ms ms)', () async {
      final store = ChatStore(databases.open('alice'))..open(at(0));
      final done = Completer<void>();
      store.watch(kDm).listen((_) {}, onDone: done.complete);
      final writes = queueWrites(store);
      await Future<void>.delayed(Duration(milliseconds: ms));

      await databases.delete('alice');

      for (final suffix in ['', '-wal', '-shm', '-journal']) {
        expect(file('alice', suffix).existsSync(), isFalse, reason: suffix);
      }
      await writes;
      await done.future;
    }, timeout: busy);

    test('closing under load keeps the data (after $ms ms)', () async {
      final store = ChatStore(databases.open('alice'))..open(at(0));
      final sub = store.watch(kDm).listen((_) {});
      final writes = queueWrites(store);
      await Future<void>.delayed(Duration(milliseconds: ms));

      final closing = databases.close('alice');
      final reopened = ChatStore(databases.open('alice'));
      await reopened.upsert([theirs(queued)]);

      expect(await count(databases.open('alice')), queued + 1);
      await closing;
      await writes;
      await sub.cancel();
    }, timeout: busy);
  }

  test('close and delete can be repeated right after each other', () async {
    for (var i = 0; i < 10; i++) {
      await ChatStore(databases.open('alice')).upsert([theirs(i)]);
      await databases.delete('alice');
      expect(file('alice').existsSync(), isFalse, reason: 'round $i');
    }
  }, timeout: busy);

  test('delete also waits for an earlier close', () async {
    final writes = queueWrites(ChatStore(databases.open('alice')));
    final closing = databases.close('alice');
    // Never used, so it closes at once while the first one is still busy.
    databases.open('alice');

    await databases.delete('alice');

    expect(file('alice').existsSync(), isFalse);
    await closing;
    await writes;
    expect(file('alice').existsSync(), isFalse);
  }, timeout: busy);

  test('closing a database that was never used creates no file', () async {
    databases.open('alice');
    await databases.close('alice');
    expect(file('alice').existsSync(), isFalse);
  });

  test('switching users does not trip the drift warning', () async {
    final printed = <String>[];
    final debugPrint = driftRuntimeOptions.debugPrint;
    driftRuntimeOptions
      ..dontWarnAboutMultipleDatabases = false
      ..debugPrint = printed.add;
    addTearDown(
      () => driftRuntimeOptions
        ..dontWarnAboutMultipleDatabases = true
        ..debugPrint = debugPrint,
    );

    databases = ChatDatabases(supportDirectory: () async => support);
    await ChatStore(databases.open('alice')).upsert([theirs(1)]);
    final closing = databases.close('alice');
    await ChatStore(databases.open('bob')).upsert([theirs(1)]);
    await closing;

    expect(printed, isEmpty);
  });

  test('a user signing in again during the delete starts empty', () async {
    await ChatStore(databases.open('alice')).upsert([theirs(1)]);
    final deleting = databases.delete('alice');
    final store = ChatStore(databases.open('alice'));
    await store.upsert([theirs(2)]);
    await deleting;
    final entries = await store.watch(kDm).first;
    expect((entries.single as SentEntry).message.id, idAt(2));
    expect(file('alice').existsSync(), isTrue);
  });
}
