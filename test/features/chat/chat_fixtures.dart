import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:petbridge/core/db/uuid_v7.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/application/conversation.dart';
import 'package:petbridge/features/chat/data/chat_database.dart';

const kMe = 'me';
const kPeer = 'peer';
const kRoom = 'r1';

const Conversation kDm = DmConversation(kRoom, kPeer);
const Conversation kNotice = NoticeConversation(kRoom);

final DateTime kT0 = DateTime.utc(2026, 11, 25, 9);

DateTime at(int minute) => kT0.add(Duration(minutes: minute));

/// The message id minted [minute] minutes after [kT0].
String idAt(int minute) =>
    '${uuidV7Floor(at(minute)).substring(0, 14)}7abc-8abc-0123456789ab';

ChatDatabase memoryDatabase() => ChatDatabase(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

ChatDelivery delivery({
  TranslationStatus translation = TranslationStatus.done,
  String? baseText,
  PolishStatus polish = PolishStatus.none,
  String? polishedText,
}) => ChatDelivery(
  id: 'd1',
  targetLang: 'en',
  translation: translation,
  baseText: baseText,
  polish: polish,
  polishedText: polishedText,
);

/// A message from [kPeer] sent [minute] minutes after [kT0].
ChatMessage theirs(
  int minute, {
  Conversation conversation = kDm,
  ChatDelivery? delivery,
  String? nickname = 'Yuki',
  String? clientMsgId,
}) => ChatMessage(
  id: idAt(minute),
  conversation: conversation,
  senderId: kPeer,
  senderNickname: nickname,
  senderPet: 'fox',
  mine: false,
  kind: MessageKind.text,
  srcLang: 'ja',
  text: 'hi',
  clientMsgId: clientMsgId,
  polishRequested: false,
  createdAt: at(minute),
  delivery: delivery,
);

/// The user's own message sent [minute] minutes after [kT0].
ChatMessage mine(
  int minute, {
  Conversation conversation = kDm,
  String? clientMsgId,
}) => ChatMessage(
  id: idAt(minute),
  conversation: conversation,
  senderId: kMe,
  mine: true,
  kind: MessageKind.text,
  srcLang: 'en',
  text: 'hello',
  clientMsgId: clientMsgId,
  polishRequested: false,
  createdAt: at(minute),
);

OutboxItem unsent(
  String clientMsgId, {
  Conversation conversation = kDm,
  int minute = 0,
  OutboxState state = OutboxState.queued,
  int attempts = 0,
  String? errorCode,
  String? errorReason,
}) => OutboxItem(
  clientMsgId: clientMsgId,
  conversation: conversation,
  kind: MessageKind.text,
  text: 'hello',
  polish: false,
  createdAt: at(minute),
  state: state,
  attempts: attempts,
  errorCode: errorCode,
  errorReason: errorReason,
);

/// [m] as the server sends it: the JSON of a `MessageView`.
Map<String, Object?> messageJson(ChatMessage m) => {
  'id': m.id,
  'room_id': m.conversation.roomId,
  'sender': {
    'user_id': m.senderId,
    'nickname': m.senderNickname,
    'pet_type': m.senderPet,
  },
  'scope': m.conversation is DmConversation ? 'dm' : 'room',
  'to_user_id': switch (m.conversation) {
    NoticeConversation() || ReplyConversation() => null,
    DmConversation(:final peerId) => m.mine ? peerId : kMe,
  },
  'parent_id': switch (m.conversation) {
    ReplyConversation(:final parentId) => parentId,
    _ => null,
  },
  'kind': m.kind.name,
  'phrase_id': m.phraseId,
  'src_lang': m.srcLang,
  'text': m.text,
  'client_msg_id': m.clientMsgId,
  'polish_requested': m.polishRequested,
  'created_at': m.createdAt.toIso8601String(),
  'delivery': switch (m.delivery) {
    null => null,
    final d => {
      'id': d.id,
      'target_lang': d.targetLang,
      'base_text': d.baseText,
      'translation_status': d.translation.name,
      'polished_text': d.polishedText,
      'polish_status': d.polish.name,
    },
  },
};
