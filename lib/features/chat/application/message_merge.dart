import 'package:petbridge/features/chat/application/chat_message.dart';

/// The message to keep when [next] arrives and [old] is already known, in
/// whatever order the two were produced. Statuses only move forward; the
/// translation and the polish are judged separately, each with its text.
ChatMessage mergeMessage(ChatMessage? old, ChatMessage next) {
  if (old == null) return next;
  return ChatMessage(
    id: next.id,
    conversation: next.conversation,
    senderId: next.senderId,
    senderNickname: next.senderNickname,
    senderPet: next.senderPet,
    mine: next.mine,
    kind: next.kind,
    phraseId: next.phraseId,
    srcLang: next.srcLang,
    text: next.text,
    clientMsgId: next.clientMsgId ?? old.clientMsgId,
    polishRequested: next.polishRequested,
    createdAt: next.createdAt,
    delivery: _mergeDelivery(old.delivery, next.delivery),
  );
}

ChatDelivery? _mergeDelivery(ChatDelivery? old, ChatDelivery? next) {
  if (old == null) return next;
  if (next == null) return old;
  final translated = next.translation.index >= old.translation.index
      ? next
      : old;
  // `done` and `fallback` share a rank, so neither replaces the other.
  final polished =
      next.polish == old.polish || _rank(next.polish) > _rank(old.polish)
      ? next
      : old;
  return ChatDelivery(
    id: next.id,
    targetLang: next.targetLang,
    translation: translated.translation,
    baseText: translated.baseText,
    polish: polished.polish,
    polishedText: polished.polishedText,
  );
}

int _rank(PolishStatus s) => switch (s) {
  PolishStatus.none => 0,
  PolishStatus.pending => 1,
  PolishStatus.done || PolishStatus.fallback => 2,
};
