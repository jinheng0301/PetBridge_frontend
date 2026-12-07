import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/pet/presentation/pet_catalog.dart';
import 'package:petbridge/features/room/presentation/room_title.dart';
import 'package:petbridge/features/widget/domain/widget_art.dart';
import 'package:petbridge/gen/exports.dart';

/// Which layout the Android widget draws (spec 6.2).
enum WidgetState {
  signedOut('signed_out'),
  solo('solo'),
  oneRoom('one_room'),
  twoRooms('two_rooms');

  new(this.json);

  final String json;
}

/// The widget's background (spec 11): day while any member is online,
/// night when everyone sleeps, alone or signed out.
enum WidgetScene {
  day('day'),
  night('night');

  new(this.json);

  final String json;
}

class WidgetMemberView {
  const new({required this.pet, required this.awake, required this.name});

  /// Android drawable name.
  final String pet;
  final bool awake;
  final String name;

  Map<String, Object?> toJson() => {'pet': pet, 'awake': awake, 'name': name};
}

class WidgetRoomView {
  const new({
    required this.roomId,
    required this.title,
    required this.members,
    required this.summary,
    required this.letter,
    required this.letterTime,
  });

  final String roomId;
  final String title;
  final List<WidgetMemberView> members;

  /// Who is online, for the two-room rows.
  final String summary;

  /// The newest letter's line; never the letter's text. In the two-room
  /// rows a room without one says so; in one room the line is left out.
  final String? letter;
  final String? letterTime;

  Map<String, Object?> toJson() => {
    'room_id': roomId,
    'title': title,
    'members': [for (final m in members) m.toJson()],
    'summary': summary,
    'letter': letter,
    'letter_time': letterTime,
  };
}

/// Everything the Android widget shows, already worded and formatted:
/// the native side only lays it out (spec 6.2).
class WidgetView {
  const new({
    required this.state,
    required this.updated,
    required this.mePet,
    required this.rooms,
    required this.soloText,
    required this.signedOutText,
    this.scene = WidgetScene.night,
  });

  static const version = 1;

  final WidgetState state;
  final String updated;
  final String? mePet;
  final List<WidgetRoomView> rooms;
  final String soloText;
  final String signedOutText;
  final WidgetScene scene;

  Map<String, Object?> toJson() => {
    'v': version,
    'state': state.json,
    'updated': updated,
    'me_pet': mePet,
    'rooms': [for (final r in rooms) r.toJson()],
    'solo_text': soloText,
    'signed_out_text': signedOutText,
    'scene': scene.json,
  };
}

/// The widget for a signed-out device.
WidgetView signedOutView(AppLocalizations l) => WidgetView(
  state: WidgetState.signedOut,
  updated: '',
  mePet: null,
  rooms: const [],
  soloText: l.widget_solo,
  signedOutText: l.widget_signed_out,
);

/// Turns [snapshot] into what the widget shows; `null` means signed out.
///
/// [roomTitles] maps a room the user does not own to its owner's
/// nickname, as last seen by the app. [privacy] replaces every nickname.
/// Times are local, `HH:mm` today and `M/d` on other days.
WidgetView buildWidgetView({
  required AppLocalizations l,
  required String localeTag,
  required WidgetSnapshot? snapshot,
  required DateTime fetchedAt,
  required DateTime now,
  required bool privacy,
  required Map<String, String> roomTitles,
}) {
  if (snapshot == null) return signedOutView(l);
  final rooms = snapshot.rooms;
  final state = switch (rooms.length) {
    0 => WidgetState.solo,
    1 when rooms.single.members.isEmpty => WidgetState.solo,
    1 => WidgetState.oneRoom,
    _ => WidgetState.twoRooms,
  };
  String when(DateTime t) => _time(t.toLocal(), now.toLocal());

  String name(String? nickname, String? petType) {
    if (privacy) return l.widget_name_hidden;
    if (nickname != null && nickname.isNotEmpty) return nickname;
    if (petType != null && isKnownPet(petType)) return petName(l, petType);
    return l.room_member_unknown;
  }

  WidgetRoomView roomView(WidgetRoom room) {
    final base = room.isOwn
        ? l.room_title_mine
        : ownerRoomTitle(l, privacy ? null : roomTitles[room.roomId]);
    final count = room.members.length + 1;
    final online = room.members
        .where((m) => m.presence == WidgetMemberPresence.online)
        .length;
    final latest = room.latestLetter;
    final from = latest == null
        ? null
        : latest.fromNickname == null || latest.fromNickname!.isEmpty
        ? l.chat_sender_deleted
        : latest.fromNickname!;
    return WidgetRoomView(
      roomId: room.roomId,
      title: state == WidgetState.oneRoom
          ? l.widget_room_count(base, count)
          : base,
      members: [
        for (final m in room.members.take(4))
          WidgetMemberView(
            pet: widgetPetImage(
              m.petType,
              awake: m.presence == WidgetMemberPresence.online,
            ),
            awake: m.presence == WidgetMemberPresence.online,
            name: name(m.nickname, m.petType),
          ),
      ],
      summary: room.members.isEmpty
          ? l.widget_room_alone
          : online == 0
          ? l.widget_room_all_asleep(count)
          : l.widget_room_summary(online, count),
      // Two rows only have room for the sender; the widget adds ✉ and time.
      letter: from == null
          ? (state == WidgetState.twoRooms ? l.widget_no_letter : null)
          : privacy
          ? l.widget_letter_hidden
          : state == WidgetState.twoRooms
          ? from
          : l.widget_letter_from(from),
      letterTime: latest == null ? null : when(latest.sentAt),
    );
  }

  return WidgetView(
    state: state,
    updated: l.widget_updated(when(fetchedAt)),
    // Asleep while waiting for a buddy; awake beside the others.
    mePet: widgetPetImage(
      snapshot.me.petType,
      awake: state == WidgetState.oneRoom,
    ),
    rooms: state == WidgetState.solo
        ? const []
        : [for (final r in rooms.take(2)) roomView(r)],
    soloText: l.widget_solo,
    signedOutText: l.widget_signed_out,
    scene:
        state != WidgetState.solo &&
            rooms.any(
              (r) => r.members.any(
                (m) => m.presence == WidgetMemberPresence.online,
              ),
            )
        ? WidgetScene.day
        : WidgetScene.night,
  );
}

String _two(int n) => n.toString().padLeft(2, '0');

String _time(DateTime t, DateTime now) =>
    t.year == now.year && t.month == now.month && t.day == now.day
    ? '${_two(t.hour)}:${_two(t.minute)}'
    : '${t.month}/${t.day}';
