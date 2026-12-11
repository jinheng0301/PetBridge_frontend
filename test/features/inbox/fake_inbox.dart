import 'package:petbridge/features/inbox/application/inbox.dart';
import 'package:petbridge/features/inbox/data/inbox_repository.dart';

InboxEntry entry(
  String id,
  String kind, {
  bool read = false,
  String? actor = 'Yuki',
  int actorCount = 1,
  String roomId = 'r1',
  String? owner = 'Yuki',
  String? noticeId,
  String? excerpt,
}) => InboxEntry(
  id: id,
  kind: kind,
  roomId: roomId,
  roomOwnerNickname: owner,
  actorName: actor,
  actorPet: 'fox',
  actorCount: actorCount,
  noticeId: noticeId,
  excerpt: excerpt,
  updatedAt: DateTime.utc(2026, 12, 10, 9),
  read: read,
);

class FakeInboxRepository implements InboxRepository {
  List<InboxEntry> items = [];
  bool unread = false;
  final readIds = <String>[];
  int readAllCalls = 0;
  int unreadCalls = 0;

  @override
  Future<({List<InboxEntry> items, bool hasMore})> list({
    String? before,
  }) async => (items: items, hasMore: false);

  @override
  Future<bool> hasUnread() async {
    unreadCalls++;
    return unread;
  }

  @override
  Future<void> markRead(String id) async {
    readIds.add(id);
    items = [
      for (final e in items)
        if (e.id == id) e.copyWith(read: true) else e,
    ];
    unread = items.any((e) => !e.read);
  }

  @override
  Future<void> markAllRead() async {
    readAllCalls++;
    items = [for (final e in items) e.copyWith(read: true)];
    unread = false;
  }
}
