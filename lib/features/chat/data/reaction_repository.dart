import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/network/dio_client.dart';
import 'package:petbridge/features/chat/application/reactions.dart';
import 'package:petbridge/gen/pet_bridge_api.dart' hide PhraseBook;

/// Emoji reactions on room notices (notice replies spec 5.4). Throws
/// [AppFailure] only.
abstract interface class ReactionRepository {
  /// `GET /rooms/{id}/reactions?ids=`: up to 100 notices at a time.
  Future<Map<String, List<Reaction>>> counts(String roomId, List<String> ids);

  /// `PUT` ([on]) or `DELETE` `/rooms/{id}/messages/{mid}/reactions/{emoji}`.
  Future<void> set(String roomId, String messageId, String emoji, bool on);
}

class ApiReactionRepository implements ReactionRepository {
  new(this._api);

  final PetBridgeApi _api;

  static const _maxIds = 100;

  @override
  Future<Map<String, List<Reaction>>> counts(String roomId, List<String> ids) =>
      _guard(() async {
        final out = <String, List<Reaction>>{};
        for (var i = 0; i < ids.length; i += _maxIds) {
          final chunk = ids.sublist(i, (i + _maxIds).clamp(0, ids.length));
          final res = await _api.messages.listReactions(
            id: roomId,
            ids: chunk.join(','),
          );
          for (final MapEntry(:key, :value) in res.data.entries) {
            out[key] = [
              for (final r in value)
                Reaction(r.emoji.value as String, r.count, mine: r.mine),
            ];
          }
        }
        return out;
      });

  @override
  Future<void> set(String roomId, String messageId, String emoji, bool on) =>
      _guard(() async {
        final e = ReactionEmoji.fromJson(emoji);
        if (on) {
          await _api.messages.addReaction(id: roomId, mid: messageId, emoji: e);
        } else {
          await _api.messages.removeReaction(
            id: roomId,
            mid: messageId,
            emoji: e,
          );
        }
      });
}

Future<T> _guard<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on Object catch (e) {
    throw AppFailure.from(e);
  }
}

final reactionRepositoryProvider = Provider<ReactionRepository>(
  (ref) => ApiReactionRepository(PetBridgeApi(ref.watch(dioProvider))),
);
