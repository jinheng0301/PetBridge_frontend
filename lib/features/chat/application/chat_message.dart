/// Chat domain objects. Built from the generated API models in `data/`;
/// the rest of the app only sees these.
library;

import 'package:petbridge/features/chat/application/conversation.dart';

enum MessageKind { text, phrase }

/// In order of progress.
enum TranslationStatus { pending, failed, done }

/// `done` and `fallback` are both final.
enum PolishStatus { none, pending, done, fallback }

/// The user's own copy of a message someone else sent.
class ChatDelivery {
  const new({
    required this.id,
    required this.targetLang,
    required this.translation,
    required this.polish,
    this.baseText,
    this.polishedText,
  });

  final String id;

  /// BCP-47 tag.
  final String targetLang;

  /// The translation.
  final String? baseText;
  final TranslationStatus translation;
  final String? polishedText;
  final PolishStatus polish;
}

/// Whether the user may ask for [m] to be polished: someone else's text,
/// translated, long enough to rewrite, and not polished (or being polished)
/// yet.
bool canPolish(ChatMessage m) {
  final d = m.delivery;
  final base = d?.baseText;
  return !m.mine &&
      m.kind == MessageKind.text &&
      d != null &&
      d.translation == TranslationStatus.done &&
      d.polish == PolishStatus.none &&
      base != null &&
      !tooShortToPolish(base);
}

final _polishNoise = RegExp(r'[\p{P}\p{S}\p{Cf}\p{Mn}\p{Me}]', unicode: true);
final _polishCjk = RegExp(
  r'[\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}\p{Script=Hangul}]',
  unicode: true,
);
final _polishSpace = RegExp(r'\s+', unicode: true);

/// The server's "too short to polish" rule (backend TRD 10.3.1, Go
/// `llm.TooShortToPolish`): after dropping punctuation, symbols (emoji) and
/// marks, at most three characters when the text has any Han, kana or
/// Hangul, otherwise at most two words. The server then copies the
/// translation over without calling the model, so the button would change
/// nothing. Keep the two in step.
bool tooShortToPolish(String s) {
  final kept = s.replaceAll(_polishNoise, ' ');
  if (!_polishCjk.hasMatch(kept)) {
    return kept.split(_polishSpace).where((w) => w.isNotEmpty).length <= 2;
  }
  return kept.replaceAll(_polishSpace, '').runes.length <= 3;
}

/// A message the server has accepted.
class ChatMessage {
  const new({
    required this.id,
    required this.conversation,
    required this.senderId,
    required this.mine,
    required this.kind,
    required this.srcLang,
    required this.text,
    required this.polishRequested,
    required this.createdAt,
    this.senderNickname,
    this.senderPet,
    this.phraseId,
    this.clientMsgId,
    this.delivery,
  });

  /// UUIDv7: sorting by id is sorting by time.
  final String id;
  final Conversation conversation;
  final String senderId;
  final String? senderNickname;
  final String? senderPet;

  /// Sent by the signed-in user, from any device.
  final bool mine;
  final MessageKind kind;
  final String? phraseId;

  /// BCP-47 tag.
  final String srcLang;

  /// The original text.
  final String text;

  /// Only on the user's own messages.
  final String? clientMsgId;
  final bool polishRequested;
  final DateTime createdAt;

  /// `null` on the user's own messages.
  final ChatDelivery? delivery;

  /// Whether the server may still change the translation or the polish.
  bool get unsettled => switch (delivery) {
    null => false,
    final d =>
      d.translation != TranslationStatus.done ||
          d.polish == PolishStatus.pending,
  };
}

/// `failed` may be retried (depending on the error), `blocked` never.
enum OutboxState { queued, sending, failed, blocked }

/// A message that has not reached the server yet.
class OutboxItem {
  const new({
    required this.clientMsgId,
    required this.conversation,
    required this.kind,
    required this.polish,
    required this.createdAt,
    required this.state,
    required this.attempts,
    this.text,
    this.phraseId,
    this.errorCode,
    this.errorReason,
  });

  /// The idempotency key; retries keep it.
  final String clientMsgId;
  final Conversation conversation;
  final MessageKind kind;
  final String? text;
  final String? phraseId;
  final bool polish;
  final DateTime createdAt;
  final OutboxState state;
  final int attempts;

  /// `error.code` and `details.reason` of the last failure.
  final String? errorCode;
  final String? errorReason;
}

/// One line of a conversation.
sealed class ChatEntry {
  const new();
}

final class SentEntry extends ChatEntry {
  const new(this.message);

  final ChatMessage message;
}

final class UnsentEntry extends ChatEntry {
  const new(this.item);

  final OutboxItem item;
}
