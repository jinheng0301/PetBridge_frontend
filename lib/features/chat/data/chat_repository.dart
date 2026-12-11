import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/network/dio_client.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/application/phrases_provider.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';
import 'package:petbridge/gen/pet_bridge_api.dart' hide PhraseBook;

/// A stretch of a room's or a conversation's history.
class ChatPage {
  new({required this.items, required this.hasMore, List<String>? ids})
    : ids = ids ?? [for (final m in items) m.id];

  /// The messages the app understands, oldest first.
  final List<ChatMessage> items;

  /// Whether there is more in the direction that was asked for.
  final bool hasMore;

  /// The ids of all the server's items, also of those left out of [items].
  /// Paging and reconciling go by these.
  final List<String> ids;
}

/// Reading and sending messages. Every method but [decode] throws
/// [AppFailure] only.
abstract interface class ChatRepository {
  /// `GET /rooms/{id}/messages`: the newest page, or the one just [before]
  /// or just [after] an id. All of the room's messages unless limited to a
  /// [conversation]. The server takes a [limit] up to 100.
  Future<ChatPage> list(
    String roomId, {
    Conversation? conversation,
    String? before,
    String? after,
    int limit = 30,
  });

  /// `POST /rooms/{id}/messages`. Safe to repeat: the server knows the
  /// item's `clientMsgId`.
  Future<ChatMessage> send(OutboxItem item);

  /// `POST /deliveries/{id}/polish`.
  Future<ChatMessage> polish(String deliveryId);

  /// `GET /config/phrases?v=`: the server's phrase book, or `null` when it
  /// is still the one of [version] (304).
  Future<PhraseBook?> phrases(String version);

  /// The message in a realtime event's `message`; `null` when the app does
  /// not understand it.
  ChatMessage? decode(Map<String, Object?> json);
}

/// [ChatRepository] as the user [_me], who decides which messages are mine
/// and which conversation a dm belongs to.
class ApiChatRepository implements ChatRepository {
  new(this._dio, this._me) : _api = PetBridgeApi(_dio);

  /// Everything orders messages by id, so only UUIDv7s as the server writes
  /// them will do.
  static final _id = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
  );

  final Dio _dio;
  final PetBridgeApi _api;
  final String _me;

  @override
  Future<ChatPage> list(
    String roomId, {
    Conversation? conversation,
    String? before,
    String? after,
    int limit = 30,
  }) => _guard(() async {
    // Not the generated client: it fails the whole page when it does not
    // understand one item.
    final room = '/api/v1/rooms/${Uri.encodeComponent(roomId)}/messages';
    final res = await _dio.get<Map<String, Object?>>(
      switch (conversation) {
        ReplyConversation(:final parentId) =>
          '$room/${Uri.encodeComponent(parentId)}/replies',
        _ => room,
      },
      queryParameters: {
        'limit': limit,
        'before': ?before,
        'after': ?after,
        ...switch (conversation) {
          null || ReplyConversation() => const {},
          NoticeConversation() => {'scope': ListMessagesScope.room.toJson()},
          DmConversation(:final peerId) => {'peer_id': peerId},
        },
      },
    );
    final data = res.data!['data']! as Map<String, Object?>;
    final raw = (data['items']! as List<Object?>)
        .whereType<Map<String, Object?>>()
        .toList();
    return ChatPage(
      items: [
        for (final m in raw.map(decode))
          if (m != null && m.conversation.roomId == roomId) m,
      ],
      hasMore: data['has_more']! as bool,
      ids: [
        for (final json in raw)
          if (json['id'] case final String id when _id.hasMatch(id)) id,
      ],
    );
  });

  @override
  Future<ChatMessage> send(OutboxItem item) => _guard(() async {
    final text = item.kind == MessageKind.text;
    final (peerId, parentId) = switch (item.conversation) {
      NoticeConversation() => (null, null),
      DmConversation(:final peerId) => (peerId, null),
      ReplyConversation(:final parentId) => (null, parentId),
    };
    final res = await _api.messages.sendMessage(
      id: item.conversation.roomId,
      body: SendMessageRequest(
        clientMsgId: item.clientMsgId,
        kind: text
            ? SendMessageRequestKind.text
            : SendMessageRequestKind.phrase,
        text: text ? item.text : null,
        phraseId: text ? null : item.phraseId,
        scope: peerId == null
            ? SendMessageRequestScope.room
            : SendMessageRequestScope.dm,
        toUserId: peerId,
        parentId: parentId,
        // Replies are only translated (notice replies spec 5.1).
        polish: text && item.polish && parentId == null,
      ),
    );
    return _understood(res.data);
  });

  @override
  Future<ChatMessage> polish(String deliveryId) => _guard(
    () async =>
        _understood((await _api.messages.polishDelivery(id: deliveryId)).data),
  );

  @override
  Future<PhraseBook?> phrases(String version) async {
    try {
      final res = await _api.config.getPhrases(v: version);
      return PhraseBook.tryParse(res.data.toJson()) ??
          (throw const AppFailure(AppFailure.unknown));
    } on Object catch (e) {
      final failure = AppFailure.from(e);
      if (failure.status == 304) return null;
      throw failure;
    }
  }

  @override
  ChatMessage? decode(Map<String, Object?> json) {
    try {
      return _message(MessageView.fromJson(json));
    } on Object {
      return null;
    }
  }

  ChatMessage _understood(MessageView view) =>
      _message(view) ?? (throw const AppFailure(AppFailure.unknown));

  ChatMessage? _message(MessageView v) {
    final conversation = _conversation(v);
    if (conversation == null || !_id.hasMatch(v.id)) return null;
    return ChatMessage(
      id: v.id,
      conversation: conversation,
      senderId: v.sender.userId,
      senderNickname: v.sender.nickname,
      senderPet: v.sender.petType,
      mine: v.sender.userId == _me,
      kind: switch (v.kind) {
        MessageViewKind.text => MessageKind.text,
        MessageViewKind.phrase => MessageKind.phrase,
      },
      phraseId: v.phraseId,
      srcLang: v.srcLang.value as String,
      text: v.text,
      clientMsgId: v.clientMsgId,
      polishRequested: v.polishRequested,
      createdAt: v.createdAt,
      delivery: switch (v.delivery) {
        null => null,
        final d => ChatDelivery(
          id: d.id,
          targetLang: d.targetLang.value as String,
          baseText: d.baseText,
          translation: switch (d.translationStatus) {
            DeliveryViewTranslationStatus.pending => TranslationStatus.pending,
            DeliveryViewTranslationStatus.failed => TranslationStatus.failed,
            DeliveryViewTranslationStatus.done => TranslationStatus.done,
          },
          polishedText: d.polishedText,
          polish: switch (d.polishStatus) {
            DeliveryViewPolishStatus.none => PolishStatus.none,
            DeliveryViewPolishStatus.pending => PolishStatus.pending,
            DeliveryViewPolishStatus.done => PolishStatus.done,
            DeliveryViewPolishStatus.fallback => PolishStatus.fallback,
          },
        ),
      },
    );
  }

  /// A dm belongs to the one of the two who is not the user.
  Conversation? _conversation(MessageView v) {
    if (v.scope == MessageViewScope.room) {
      final parent = v.parentId;
      return parent == null
          ? NoticeConversation(v.roomId)
          : ReplyConversation(v.roomId, parent);
    }
    final from = v.sender.userId;
    final to = v.toUserId;
    if (to == null || (from == _me) == (to == _me)) return null;
    return DmConversation(v.roomId, from == _me ? to : from);
  }
}

Future<T> _guard<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on Object catch (e) {
    throw AppFailure.from(e);
  }
}

/// The signed-in user's repository; `null` unless the session is ready.
final chatRepositoryProvider = Provider<ChatRepository?>((ref) {
  final userId = ref.watch(readyUserIdProvider);
  if (userId == null) return null;
  return ApiChatRepository(ref.watch(dioProvider), userId);
});
