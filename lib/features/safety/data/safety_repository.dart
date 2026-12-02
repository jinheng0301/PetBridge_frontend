import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/network/dio_client.dart';
import 'package:petbridge/features/safety/application/report_reason.dart';
import 'package:petbridge/gen/pet_bridge_api.dart';

/// Someone the user blocked (`GET /blocks`).
class BlockedPerson {
  const new({
    required this.userId,
    required this.blockedAt,
    this.nickname,
    this.petType,
  });

  final String userId;

  /// `null` once their account is erased.
  final String? nickname;
  final String? petType;
  final DateTime blockedAt;
}

/// Blocks and reports. Every method throws [AppFailure] only.
abstract interface class SafetyRepository {
  /// Newest first, as the server sends it.
  Future<List<BlockedPerson>> listBlocks();

  /// Idempotent on the server.
  Future<void> block(String userId);

  Future<void> unblock(String userId);

  /// [note] is trimmed and left out when blank.
  Future<void> report({
    required String targetUserId,
    required String roomId,
    required ReportReason reason,
    String? messageId,
    String? note,
  });
}

class ApiSafetyRepository implements SafetyRepository {
  new(this._api);

  final PetBridgeApi _api;

  @override
  Future<List<BlockedPerson>> listBlocks() => _guard(() async {
    final res = await _api.safety.listBlocks();
    return [
      for (final b in res.data.items)
        BlockedPerson(
          userId: b.userId,
          nickname: b.nickname,
          petType: b.petType,
          blockedAt: b.blockedAt,
        ),
    ];
  });

  @override
  Future<void> block(String userId) =>
      _guard(() => _api.safety.blockUser(body: BlockRequest(userId: userId)));

  @override
  Future<void> unblock(String userId) =>
      _guard(() => _api.safety.unblockUser(userId: userId));

  @override
  Future<void> report({
    required String targetUserId,
    required String roomId,
    required ReportReason reason,
    String? messageId,
    String? note,
  }) => _guard(() async {
    final trimmed = note?.trim();
    await _api.safety.reportUser(
      body: ReportRequest(
        targetUserId: targetUserId,
        roomId: roomId,
        messageId: messageId,
        reason: ReportRequestReason.values.firstWhere(
          (r) => r.value == reason.wire,
        ),
        note: trimmed == null || trimmed.isEmpty ? null : trimmed,
      ),
    );
  });
}

Future<T> _guard<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on Object catch (e) {
    throw AppFailure.from(e);
  }
}

final safetyRepositoryProvider = Provider<SafetyRepository>(
  (ref) => ApiSafetyRepository(PetBridgeApi(ref.watch(dioProvider))),
);
