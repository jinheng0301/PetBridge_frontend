import 'package:petbridge/features/chat/application/reactions.dart';
import 'package:petbridge/features/chat/data/reaction_repository.dart';

class FakeReactionRepository implements ReactionRepository {
  Map<String, List<Reaction>> answer = {};
  final loads = <List<String>>[];
  final sets = <(String, String, bool)>[];
  Exception? fail;
  bool failLoad = false;

  @override
  Future<Map<String, List<Reaction>>> counts(
    String roomId,
    List<String> ids,
  ) async {
    loads.add(ids);
    if (failLoad) throw Exception('network');
    return answer;
  }

  @override
  Future<void> set(
    String roomId,
    String messageId,
    String emoji,
    bool on,
  ) async {
    sets.add((messageId, emoji, on));
    final f = fail;
    if (f != null) throw f;
  }
}
