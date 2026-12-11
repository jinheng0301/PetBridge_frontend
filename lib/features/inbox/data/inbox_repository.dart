import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/network/dio_client.dart';
import 'package:petbridge/features/inbox/application/inbox.dart';
import 'package:petbridge/gen/pet_bridge_api.dart' hide PhraseBook;

/// The user's inbox (notice replies spec 5.6). Throws [AppFailure] only.
abstract interface class InboxRepository {
  /// `GET /inbox`: newest first; [before] is the last id of the page before.
  Future<({List<InboxEntry> items, bool hasMore})> list({String? before});

  /// `GET /inbox/unread`.
  Future<bool> hasUnread();

  /// `POST /inbox/{id}/read`.
  Future<void> markRead(String id);

  /// `POST /inbox/read-all`.
  Future<void> markAllRead();
}

class ApiInboxRepository implements InboxRepository {
  new(this._dio) : _api = PetBridgeApi(_dio);

  final Dio _dio;
  final PetBridgeApi _api;

  @override
  Future<({List<InboxEntry> items, bool hasMore})> list({String? before}) =>
      _guard(() async {
        // Not the generated client: one item of a kind this build does not
        // know must not fail the page.
        final res = await _dio.get<Map<String, Object?>>(
          '/api/v1/inbox',
          queryParameters: {'before': ?before},
        );
        final data = res.data!['data']! as Map<String, Object?>;
        return (
          items: [
            for (final raw in data['items']! as List<Object?>)
              if (raw is Map<String, Object?>) ?_entry(raw),
          ],
          hasMore: data['has_more']! as bool,
        );
      });

  static InboxEntry? _entry(Map<String, Object?> json) {
    try {
      final v = InboxItem.fromJson(json);
      return InboxEntry(
        id: v.id,
        kind: v.kind.value as String,
        roomId: v.roomId,
        roomOwnerNickname: v.roomOwnerNickname,
        actorName: v.actor?.nickname,
        actorPet: v.actor?.petType,
        actorCount: v.actorCount,
        noticeId: v.noticeId,
        excerpt: v.excerpt,
        updatedAt: v.updatedAt,
        read: v.read,
      );
    } on Object {
      return null;
    }
  }

  @override
  Future<bool> hasUnread() =>
      _guard(() async => (await _api.inbox.inboxUnread()).data.hasUnread);

  @override
  Future<void> markRead(String id) =>
      _guard(() => _api.inbox.readInboxItem(id: id));

  @override
  Future<void> markAllRead() => _guard(_api.inbox.readAllInbox);
}

Future<T> _guard<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on Object catch (e) {
    throw AppFailure.from(e);
  }
}

final inboxRepositoryProvider = Provider<InboxRepository>(
  (ref) => ApiInboxRepository(ref.watch(dioProvider)),
);
