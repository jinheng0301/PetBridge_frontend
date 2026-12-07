import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/onboarding/application/locale_resolver.dart';
import 'package:petbridge/features/widget/domain/widget_view.dart';
import 'package:petbridge/gen/exports.dart';

final AppLocalizations zh = lookupAppLocalizations(localeFromTag('zh-Hans'));
final AppLocalizations en = lookupAppLocalizations(localeFromTag('en'));

// Local times, so "today" does not depend on the machine's time zone.
final now = DateTime(2026, 12, 7, 19, 5);
final fetchedAt = DateTime(2026, 12, 7, 19, 2);

WidgetMember member(
  String id, {
  String? nickname,
  String? pet = 'thinker_owl',
  bool online = true,
}) => WidgetMember(
  userId: id,
  nickname: nickname,
  petType: pet,
  presence: online ? WidgetMemberPresence.online : WidgetMemberPresence.offline,
);

WidgetRoomLatestLetter letter(String? from, DateTime at) =>
    WidgetRoomLatestLetter(
      fromNickname: from,
      scope: WidgetRoomLatestLetterScope.room,
      sentAt: at,
    );

WidgetRoom room(
  String id, {
  bool own = true,
  List<WidgetMember> members = const [],
  WidgetRoomLatestLetter? latest,
}) =>
    WidgetRoom(roomId: id, isOwn: own, members: members, latestLetter: latest);

WidgetSnapshot snap(
  List<WidgetRoom> rooms, {
  String? me = 'easygoing_alpaca',
}) => WidgetSnapshot(
  generatedAt: fetchedAt,
  me: WidgetSnapshotMe(petType: me),
  rooms: rooms,
);

WidgetView build(
  WidgetSnapshot? s, {
  AppLocalizations? l,
  String tag = 'zh-Hans',
  bool privacy = false,
  Map<String, String> titles = const {},
  DateTime? fetched,
}) => buildWidgetView(
  l: l ?? zh,
  localeTag: tag,
  snapshot: s,
  fetchedAt: fetched ?? fetchedAt,
  now: now,
  privacy: privacy,
  roomTitles: titles,
);

void main() {
  test('null snapshot is signed out', () {
    final v = build(null);
    expect(v.state, WidgetState.signedOut);
    expect(v.signedOutText, '打开 PetBridge 登录');
    expect(signedOutView(zh).state, WidgetState.signedOut);
  });

  test('no rooms is solo', () {
    final v = build(snap(const []));
    expect(v.state, WidgetState.solo);
    expect(v.mePet, 'pet_easygoing_alpaca_sleep');
    expect(v.soloText, '打瞌睡中，等一个搭子');
  });

  test('own room alone is solo', () {
    expect(build(snap([room('r1')])).state, WidgetState.solo);
  });

  test('one room with members', () {
    final v = build(
      snap([
        room(
          'r1',
          members: [
            member('a', nickname: 'Mika'),
            member('b', nickname: '준호', pet: 'happy_shiba', online: false),
          ],
          latest: letter('Mika', DateTime(2026, 12, 7, 18, 58)),
        ),
      ]),
    );
    expect(v.state, WidgetState.oneRoom);
    expect(v.updated, '19:02 更新');
    expect(v.mePet, 'pet_easygoing_alpaca_awake');
    final r = v.rooms.single;
    expect(r.title, '我的小屋 · 3 人');
    expect(r.members.map((m) => m.name), ['Mika', '준호']);
    expect(r.members.map((m) => m.pet), [
      'pet_thinker_owl_awake',
      'pet_happy_shiba_sleep',
    ]);
    expect(r.members.map((m) => m.awake), [true, false]);
    expect(r.letter, 'Mika 寄来一封信');
    expect(r.letterTime, '18:58');
  });

  test('one room without a letter has none', () {
    final v = build(
      snap([
        room('r1', members: [member('a', nickname: 'Mika')]),
      ]),
    );
    expect(v.rooms.single.letter, isNull);
    expect(v.rooms.single.letterTime, isNull);
  });

  group('two rooms', () {
    WidgetView two({
      bool privacy = false,
      Map<String, String> titles = const {},
    }) => build(
      snap([
        room(
          'own',
          members: [
            member('a', nickname: 'Mika'),
            member('b', nickname: 'Leo', online: false),
          ],
          latest: letter('Mika', DateTime(2026, 12, 7, 18, 30)),
        ),
        room(
          'theirs',
          own: false,
          members: [
            member('c', nickname: 'Sora', online: false),
            member('d', nickname: 'Yui', online: false),
            member('e', nickname: 'Kai', online: false),
          ],
        ),
      ]),
      privacy: privacy,
      titles: titles,
    );

    test('rows keep the snapshot order', () {
      final v = two(titles: {'theirs': 'Sora'});
      expect(v.state, WidgetState.twoRooms);
      expect(v.rooms.map((r) => r.roomId), ['own', 'theirs']);
      expect(v.rooms.first.title, '我的小屋');
      expect(v.rooms.first.summary, '1 在线 · 共 3 人');
      // Two rows are short: the sender only; the widget adds ✉ and time.
      expect(v.rooms.first.letter, 'Mika');
      expect(v.rooms.last.title, 'Sora的小屋');
      expect(v.rooms.last.summary, '都在睡 · 共 4 人');
      expect(v.rooms.last.letter, '暂无新信');
      expect(v.rooms.last.letterTime, isNull);
    });

    test('other room title cache miss is friend', () {
      expect(two().rooms.last.title, zh.room_title_friend);
    });

    test('a room with only the user waits for a buddy', () {
      final v = build(
        snap([
          room('own'),
          room('theirs', own: false, members: [member('c')]),
        ]),
      );
      expect(v.state, WidgetState.twoRooms);
      expect(v.rooms.first.summary, '等一个搭子');
    });

    test('privacy also hides the owner in the title', () {
      final v = two(privacy: true, titles: {'theirs': 'Sora'});
      expect(v.rooms.last.title, zh.room_title_friend);
      expect(v.rooms.first.letter, '收到一封信');
    });
  });

  test('privacy hides every nickname', () {
    final v = build(
      snap([
        room(
          'r1',
          own: false,
          members: [
            member('a', nickname: 'Mika'),
            member('b', nickname: 'Leo'),
          ],
          latest: letter('Mika', DateTime(2026, 12, 7, 18)),
        ),
      ]),
      privacy: true,
      titles: {'r1': 'Leo'},
    );
    final r = v.rooms.single;
    expect(r.members.map((m) => m.name), ['搭子', '搭子']);
    expect(r.letter, '收到一封信');
    expect(r.title, '${zh.room_title_friend} · 3 人');
    final json = jsonEncode(v.toJson());
    expect(json, isNot(contains('Mika')));
    expect(json, isNot(contains('Leo')));
  });

  test('missing nickname falls back to pet name', () {
    final v = build(
      snap([
        room('r1', members: [member('a', pet: 'leader_lion')]),
      ]),
    );
    expect(v.rooms.single.members.single.name, zh.pet_leader_lion_name);
  });

  test('unknown pet and no nickname is unknown', () {
    final v = build(
      snap([
        room('r1', members: [member('a', pet: 'dragon')]),
      ]),
    );
    final m = v.rooms.single.members.single;
    expect(m.name, zh.room_member_unknown);
    expect(m.pet, 'pet_default_awake');
  });

  test('deleted sender is deleted user', () {
    final v = build(
      snap([
        room(
          'r1',
          members: [member('a')],
          latest: letter(null, DateTime(2026, 12, 7, 9)),
        ),
      ]),
    );
    expect(v.rooms.single.letter, '已注销用户 寄来一封信');
  });

  test('missing own pet uses default', () {
    expect(build(snap(const [], me: null)).mePet, 'pet_default_sleep');
  });

  test('time today is Hm, another day is Md', () {
    final v = build(
      snap([
        room(
          'r1',
          members: [member('a')],
          latest: letter('A', DateTime(2026, 12, 5, 8, 15)),
        ),
      ]),
      fetched: DateTime(2026, 12, 6, 23, 40),
    );
    expect(v.updated, '12/6 更新');
    expect(v.rooms.single.letterTime, '12/5');
    final e = build(
      snap([
        room(
          'r1',
          members: [member('a')],
          latest: letter('A', DateTime(2026, 12, 7, 8, 15)),
        ),
      ]),
      l: en,
      tag: 'en',
    );
    expect(e.updated, 'Updated 19:02');
    expect(e.rooms.single.letterTime, '08:15');
    expect(e.rooms.single.letter, 'A sent a letter');
  });

  test('utc times are shown in local time', () {
    final sent = DateTime(2026, 12, 7, 18, 58);
    final v = build(
      snap([
        room('r1', members: [member('a')], latest: letter('A', sent.toUtc())),
      ]),
      fetched: fetchedAt.toUtc(),
    );
    expect(v.rooms.single.letterTime, '18:58');
    expect(v.updated, '19:02 更新');
  });

  group('scene', () {
    test('someone online is day', () {
      final v = build(
        snap([
          room('r1', members: [member('a')]),
        ]),
      );
      expect(v.scene, WidgetScene.day);
      expect(v.toJson()['scene'], 'day');
    });

    test('everyone asleep is night', () {
      final v = build(
        snap([
          room('r1', members: [member('a', online: false)]),
        ]),
      );
      expect(v.scene, WidgetScene.night);
      expect(v.toJson()['scene'], 'night');
    });

    test('one online member in either room makes it day', () {
      final v = build(
        snap([
          room('own', members: [member('a', online: false)]),
          room('theirs', own: false, members: [member('b')]),
        ]),
      );
      expect(v.scene, WidgetScene.day);
    });

    test('solo and signed out are night', () {
      expect(build(snap(const [])).scene, WidgetScene.night);
      expect(build(null).scene, WidgetScene.night);
    });
  });

  test('two rooms with a deleted sender say deleted user', () {
    final v = build(
      snap([
        room('own', members: [member('a')]),
        room(
          'theirs',
          own: false,
          members: [member('b')],
          latest: letter(null, DateTime(2026, 12, 7, 9)),
        ),
      ]),
    );
    expect(v.rooms.last.letter, zh.chat_sender_deleted);
  });

  test('json shape', () {
    final json = build(
      snap([
        room(
          'r1',
          members: [member('a', nickname: 'Mika')],
          latest: letter('Mika', DateTime(2026, 12, 7, 18)),
        ),
      ]),
    ).toJson();
    expect(
      json.keys,
      containsAll([
        'v',
        'state',
        'updated',
        'me_pet',
        'rooms',
        'solo_text',
        'signed_out_text',
        'scene',
      ]),
    );
    expect(json['v'], 1);
    expect(json['state'], 'one_room');
    final r = (json['rooms']! as List).single as Map<String, Object?>;
    expect(
      r.keys,
      containsAll([
        'room_id',
        'title',
        'members',
        'summary',
        'letter',
        'letter_time',
      ]),
    );
    final m = (r['members']! as List).single as Map<String, Object?>;
    expect(m, {'pet': 'pet_thinker_owl_awake', 'awake': true, 'name': 'Mika'});
    expect(jsonDecode(jsonEncode(json)), json);
  });
}
