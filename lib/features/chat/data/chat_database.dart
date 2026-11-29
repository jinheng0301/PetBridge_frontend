import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';

part 'chat_database.g.dart';

// Times are microseconds since the epoch, UTC. A conversation is stored as
// its room id plus `Conversation.key`.

@DataClassName('MessageRow')
@TableIndex(
  name: 'messages_conversation',
  columns: {#roomId, #conversationKey, #id},
)
@TableIndex(name: 'messages_room', columns: {#roomId, #id})
class Messages extends Table {
  TextColumn get id => text()();
  TextColumn get roomId => text()();
  TextColumn get conversationKey => text()();
  TextColumn get senderId => text()();
  TextColumn get senderNickname => text().nullable()();
  TextColumn get senderPet => text().nullable()();
  BoolColumn get mine => boolean()();
  TextColumn get kind => textEnum<MessageKind>()();
  TextColumn get phraseId => text().nullable()();
  TextColumn get srcLang => text()();
  TextColumn get body => text()();
  TextColumn get clientMsgId => text().nullable()();
  BoolColumn get polishRequested => boolean()();
  IntColumn get createdAt => integer()();

  /// The delivery columns are all null when there is none.
  TextColumn get deliveryId => text().nullable()();
  TextColumn get targetLang => text().nullable()();
  TextColumn get baseText => text().nullable()();
  TextColumn get translation => textEnum<TranslationStatus>().nullable()();
  TextColumn get polishedText => text().nullable()();
  TextColumn get polish => textEnum<PolishStatus>().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('OutboxRow')
class Outbox extends Table {
  TextColumn get clientMsgId => text()();
  TextColumn get roomId => text()();
  TextColumn get conversationKey => text()();
  TextColumn get kind => textEnum<MessageKind>()();
  TextColumn get body => text().nullable()();
  TextColumn get phraseId => text().nullable()();
  BoolColumn get polish => boolean()();
  IntColumn get createdAt => integer()();
  TextColumn get state => textEnum<OutboxState>()();
  IntColumn get attempts => integer()();
  TextColumn get errorCode => text().nullable()();
  TextColumn get errorReason => text().nullable()();

  @override
  Set<Column> get primaryKey => {clientMsgId};
}

@DataClassName('RoomSyncRow')
class RoomSyncs extends Table {
  @override
  String get tableName => 'room_sync';

  TextColumn get roomId => text()();
  BoolColumn get synced => boolean()();
  TextColumn get cursor => text().nullable()();
  TextColumn get baseline => text().nullable()();

  @override
  Set<Column> get primaryKey => {roomId};
}

@DataClassName('ConversationStateRow')
class Conversations extends Table {
  TextColumn get roomId => text()();
  TextColumn get conversationKey => text()();
  TextColumn get lastReadId => text().nullable()();
  BoolColumn get reachedStart => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {roomId, conversationKey};
}

/// The cached phrase book: a single row, always under id 0.
@DataClassName('PhrasesRow')
class Phrases extends Table {
  IntColumn get id => integer().withDefault(const Constant(0))();
  TextColumn get version => text()();
  TextColumn get json => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One user's chat data.
@DriftDatabase(tables: [Messages, Outbox, RoomSyncs, Conversations, Phrases])
class ChatDatabase extends _$ChatDatabase {
  new(super.e);

  final Set<Future<void>> _calls = {};
  Future<void>? _closing;

  /// True from the moment [close] is called.
  bool get isClosed => _closing != null;

  /// Runs [call] and makes [close] wait for it. Everything that touches an
  /// open database goes through here: the background isolate answers a
  /// close before SQLite is done with a running transaction, so the file
  /// would still be in use when [close] completes.
  Future<T> track<T>(Future<T> Function() call) {
    final result = call();
    final settled = result.then<void>((_) {}, onError: (Object _) {});
    _calls.add(settled);
    return result.whenComplete(() => _calls.remove(settled));
  }

  @override
  int get schemaVersion => 1;

  @override
  Future<void> close() => _closing ??= _close();

  Future<void> _close() async {
    // Let isClosed turn true first, so that no new calls come in.
    await Future<void>.value();
    while (_calls.isNotEmpty) {
      await Future.wait(_calls.toList());
    }
    await super.close();
  }
}

/// The only owner of open [ChatDatabase]s: one file per user, at
/// `<application support>/chat/<user id>.sqlite`. Android's backup rules
/// exclude that directory (`res/xml/backup_rules.xml`).
class ChatDatabases {
  new({this._supportDirectory = getApplicationSupportDirectory}) {
    // Drift warns in debug builds when a second instance is created before
    // the first has closed, as it does on a user switch. That is dangerous
    // only for two instances on one file: here every user has their own
    // file, and a file is not opened again until its last close is over.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  }

  final Future<Directory> Function() _supportDirectory;
  final Map<String, ChatDatabase> _open = {};

  /// Per user: completes, never with an error, once every close and delete
  /// so far has finished. A database opened later waits for it.
  final Map<String, Future<void>> _pending = {};

  /// The user's database, created when it does not exist. The same instance
  /// until it is closed.
  ChatDatabase open(String userId) => _open[userId] ??= _create(userId);

  ChatDatabase _create(String userId) {
    // Read now: a later close() waits for the opener, so the opener must
    // not wait for that close().
    final before = _pending[userId];
    return ChatDatabase(
      LazyDatabase(() async {
        await before;
        final file = await _file(userId);
        await file.parent.create(recursive: true);
        return NativeDatabase.createInBackground(file);
      }),
    );
  }

  Future<void> close(String userId) {
    final db = _open.remove(userId);
    if (db == null) return _pending[userId] ?? Future.value();
    return _track(userId, db.close());
  }

  /// Closes the user's database and deletes its files.
  Future<void> delete(String userId) => _track(userId, _delete(userId));

  Future<void> _delete(String userId) async {
    // The files must go even if closing fails.
    close(userId).ignore();
    // Every close so far, not only the one just started.
    await _pending[userId];
    final main = await _file(userId);
    for (final suffix in const ['', '-wal', '-shm', '-journal']) {
      final file = File('${main.path}$suffix');
      // Nothing can be created in between: new instances wait for this.
      if (file.existsSync()) await file.delete();
    }
  }

  Future<void> _track(String userId, Future<void> work) {
    final previous = _pending[userId];
    _pending[userId] = work
        .then<void>((_) {}, onError: (Object _) {})
        .then((_) => previous);
    return work;
  }

  Future<File> _file(String userId) async =>
      File('${(await _supportDirectory()).path}/chat/$userId.sqlite');
}

final chatDatabasesProvider = Provider<ChatDatabases>((_) => ChatDatabases());
