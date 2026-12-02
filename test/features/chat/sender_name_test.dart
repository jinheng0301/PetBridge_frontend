import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/features/chat/application/chat_message.dart';
import 'package:petbridge/features/chat/presentation/sender_name.dart';
import 'package:petbridge/features/room/application/room.dart';
import 'package:petbridge/features/room/application/room_live.dart';

import '../../helpers/pump_app.dart';
import 'chat_fixtures.dart';

void main() {
  ChatMessage from({String? nickname, String? pet}) {
    final m = theirs(1, nickname: nickname);
    return ChatMessage(
      id: m.id,
      conversation: m.conversation,
      senderId: m.senderId,
      senderNickname: nickname,
      senderPet: pet,
      mine: false,
      kind: m.kind,
      srcLang: m.srcLang,
      text: m.text,
      polishRequested: false,
      createdAt: m.createdAt,
    );
  }

  test('a member in the room is called by their name now', () {
    final names = RoomNames(const [
      LiveMember(
        userId: kPeer,
        seatNo: 2,
        role: RoomRole.member,
        presence: Presence.online,
        nickname: 'Now',
      ),
    ]);
    expect(senderName(en, from(nickname: 'Then'), names), 'Now');
  });

  test('someone gone keeps the name the message came with', () {
    expect(senderName(en, from(nickname: 'Then'), RoomNames.empty), 'Then');
  });

  test('an erased sender is a deleted user, not their pet', () {
    expect(
      senderName(en, from(pet: 'thinker_owl'), RoomNames.empty),
      en.chat_sender_deleted,
    );
  });
}
