import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/gen/pet_bridge_api.dart';

void main() {
  test('Profile decodes the onboarded user', () {
    final profile = Profile.fromJson(const {
      'id': '6f1c2a9e-3b7d-4c1e-9a2f-1d2e3f4a5b6c',
      'onboarded': true,
      'account_state': 'active',
      'delete_after': null,
      'nickname': 'Aki',
      'mbti': 'ENFP',
      'pet_type': 'happy_shiba',
      'native_lang': 'ja',
      'age_band': '18_plus',
      'tz': 'Asia/Tokyo',
    });

    expect(profile.onboarded, isTrue);
    expect(profile.petType, 'happy_shiba');
  });

  test('Profile decodes a new user with null fields', () {
    final profile = Profile.fromJson(const {
      'id': '6f1c2a9e-3b7d-4c1e-9a2f-1d2e3f4a5b6c',
      'nickname': null,
      'native_lang': null,
      'mbti': null,
      'pet_type': null,
      'age_band': null,
      'tz': null,
      'onboarded': false,
      'account_state': 'active',
      'delete_after': null,
    });

    expect(profile.onboarded, isFalse);
    expect(profile.nativeLang, isNull);
    expect(profile.ageBand, isNull);
  });

  test('OnboardingRequest encodes snake_case', () {
    final json = OnboardingRequest.fromJson(const {
      'nickname': 'Aki',
      'mbti': 'ENFP',
      'native_lang': 'ja',
      'age_band': '18_plus',
      'tz': 'Asia/Tokyo',
    }).toJson();

    expect(json, containsPair('native_lang', 'ja'));
    expect(json, containsPair('age_band', '18_plus'));
    expect(json, containsPair('tz', 'Asia/Tokyo'));
  });

  test('RoomDetail decodes regen_remaining_today, null for joined rooms', () {
    Map<String, Object?> room({required bool own, int? left}) => {
      'id': '6f1c2a9e-3b7d-4c1e-9a2f-1d2e3f4a5b6c',
      'is_owner': own,
      'status': 'open',
      'member_count': 1,
      'capacity': 5,
      'members': const <Object?>[],
      'regen_remaining_today': left,
    };

    expect(
      RoomDetail.fromJson(room(own: true, left: 2)).regenRemainingToday,
      2,
    );
    expect(RoomDetail.fromJson(room(own: false)).regenRemainingToday, isNull);
  });

  Map<String, Object?> message({
    String? clientMsgId,
    Map<String, Object?>? delivery,
    String? parentId,
  }) => {
    'id': '0193a1b2-0000-7000-8000-000000000001',
    'room_id': '6f1c2a9e-3b7d-4c1e-9a2f-1d2e3f4a5b6c',
    'sender': {
      'user_id': '7a1c2a9e-3b7d-4c1e-9a2f-1d2e3f4a5b6c',
      'nickname': 'Aki',
      'pet_type': 'happy_shiba',
    },
    'scope': 'dm',
    'to_user_id': '8b1c2a9e-3b7d-4c1e-9a2f-1d2e3f4a5b6c',
    'kind': 'text',
    'phrase_id': null,
    'src_lang': 'ja',
    'text': 'おはよう',
    'client_msg_id': clientMsgId,
    'polish_requested': false,
    'created_at': '2026-11-25T01:02:03.456Z',
    'delivery': delivery,
    'parent_id': parentId,
  };

  test("MessageView carries a reply's parent_id", () {
    const parent = '0193a1b2-0000-7000-8000-0000000000aa';
    expect(MessageView.fromJson(message()).parentId, isNull);
    expect(MessageView.fromJson(message(parentId: parent)).parentId, parent);
  });

  test('MessageView without parent_id is a top-level message', () {
    // A server without the field (old build, unmigrated database) must not
    // make every message undecodable.
    final json = message()..remove('parent_id');
    expect(MessageView.fromJson(json).parentId, isNull);
  });

  test('MessageView decodes the sender view with null delivery', () {
    final view = MessageView.fromJson(message(clientMsgId: 'c1'));

    expect(view.clientMsgId, 'c1');
    expect(view.delivery, isNull);
    expect(view.scope, MessageViewScope.dm);
  });

  test('MessageView decodes a receiver view', () {
    final view = MessageView.fromJson(
      message(
        delivery: {
          'id': '0193a1b2-0000-7000-8000-000000000002',
          'target_lang': 'en',
          'base_text': null,
          'translation_status': 'pending',
          'polished_text': null,
          'polish_status': 'none',
        },
      ),
    );

    expect(view.clientMsgId, isNull);
    expect(
      view.delivery?.translationStatus,
      DeliveryViewTranslationStatus.pending,
    );
    expect(view.delivery?.baseText, isNull);
    expect(view.delivery?.polishStatus, DeliveryViewPolishStatus.none);
  });

  test('MessagePage decodes an empty page', () {
    final page = MessagePage.fromJson(const {
      'items': <Object?>[],
      'has_more': false,
    });

    expect(page.items, isEmpty);
    expect(page.hasMore, isFalse);
  });
  test('Profile decodes an account pending deletion', () {
    final profile = Profile.fromJson(const {
      'id': '6f1c2a9e-3b7d-4c1e-9a2f-1d2e3f4a5b6c',
      'onboarded': true,
      'account_state': 'pending_deletion',
      'delete_after': '2026-12-05T00:00:00Z',
    });

    expect(profile.accountState, AccountState.pendingDeletion);
    expect(profile.deleteAfter, DateTime.utc(2026, 12, 5));
  });

  test('ShareCard decodes the poster data', () {
    final card = ShareCard.fromJson(const {
      'code': '98NX5RW3',
      'status': 'used',
      'expires_at': '2026-12-09T00:00:00Z',
      'pet_type': 'happy_shiba',
      'member_count': 3,
      'capacity': 5,
      'member_pets': ['happy_shiba', 'lone_leopard'],
    });

    expect(card.status, ShareCardStatus.used);
    expect(card.memberPets, ['happy_shiba', 'lone_leopard']);
    expect(card.capacity, 5);
  });
}
