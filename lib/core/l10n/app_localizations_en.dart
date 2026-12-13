// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'PetBridge';

  @override
  String get err_UNKNOWN => 'Something went wrong. Please try again.';

  @override
  String get err_NETWORK =>
      'Can\'t reach the server. Check your connection and try again.';

  @override
  String get err_NOT_READY =>
      'The service is temporarily unavailable. Please try again in a moment.';

  @override
  String get err_VALIDATION_FAILED =>
      'Some of the information isn\'t valid. Please check and try again.';

  @override
  String get err_PROVIDER_NOT_CONFIGURED =>
      'This sign-in method isn\'t available right now.';

  @override
  String get err_ACCOUNT_DISABLED => 'This account has been disabled.';

  @override
  String get err_RATE_LIMITED =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get pet_lone_leopard_name => 'Lone Leopard';

  @override
  String get pet_lone_leopard_intro =>
      'Quiet and far-sighted. Lone Leopard makes a plan, then sees it through on its own terms.';

  @override
  String get pet_leader_lion_name => 'Leader Lion';

  @override
  String get pet_leader_lion_intro =>
      'Bold and decisive. Leader Lion sets the direction and gets everyone moving.';

  @override
  String get pet_thinker_owl_name => 'Thinker Owl';

  @override
  String get pet_thinker_owl_intro =>
      'Curious and logical. Thinker Owl loves asking why and turning ideas over.';

  @override
  String get pet_clever_fox_name => 'Clever Fox';

  @override
  String get pet_clever_fox_intro =>
      'Quick-witted and playful. Clever Fox always has a new idea or a fun debate ready.';

  @override
  String get pet_guardian_deer_name => 'Guardian Deer';

  @override
  String get pet_guardian_deer_intro =>
      'Gentle and insightful. Guardian Deer quietly understands what others feel.';

  @override
  String get pet_guide_dolphin_name => 'Guide Dolphin';

  @override
  String get pet_guide_dolphin_intro =>
      'Warm and encouraging. Guide Dolphin brings people together and lifts them up.';

  @override
  String get pet_healing_rabbit_name => 'Healing Rabbit';

  @override
  String get pet_healing_rabbit_intro =>
      'Kind and dreamy. Healing Rabbit listens closely and makes friends feel safe.';

  @override
  String get pet_happy_shiba_name => 'Happy Shiba';

  @override
  String get pet_happy_shiba_intro =>
      'Cheerful and full of ideas. Happy Shiba turns any day into an adventure.';

  @override
  String get pet_steady_beaver_name => 'Steady Beaver';

  @override
  String get pet_steady_beaver_intro =>
      'Reliable and hardworking. Steady Beaver builds things carefully, one step at a time.';

  @override
  String get pet_order_sheepdog_name => 'Order Sheepdog';

  @override
  String get pet_order_sheepdog_intro =>
      'Organized and dependable. Order Sheepdog keeps everyone on track.';

  @override
  String get pet_guardian_penguin_name => 'Guardian Penguin';

  @override
  String get pet_guardian_penguin_intro =>
      'Loyal and caring. Guardian Penguin remembers the little things that matter.';

  @override
  String get pet_warm_otter_name => 'Warm Otter';

  @override
  String get pet_warm_otter_intro =>
      'Friendly and attentive. Warm Otter makes sure no one feels left out.';

  @override
  String get pet_calm_blackcat_name => 'Calm Black Cat';

  @override
  String get pet_calm_blackcat_intro =>
      'Cool-headed and handy. Calm Black Cat stays steady and fixes what\'s broken.';

  @override
  String get pet_daring_falcon_name => 'Daring Falcon';

  @override
  String get pet_daring_falcon_intro =>
      'Energetic and fearless. Daring Falcon jumps in first and figures it out on the way.';

  @override
  String get pet_easygoing_alpaca_name => 'Easygoing Alpaca';

  @override
  String get pet_easygoing_alpaca_intro =>
      'Relaxed and artistic. Easygoing Alpaca enjoys the moment and notices beauty everywhere.';

  @override
  String get pet_party_parrot_name => 'Party Parrot';

  @override
  String get pet_party_parrot_intro =>
      'Lively and fun. Party Parrot brings the energy wherever it goes.';

  @override
  String get quiz_ei_prompt =>
      'After a busy week, on the weekend you\'d rather…';

  @override
  String get quiz_ei_a => 'Go out with friends and have fun';

  @override
  String get quiz_ei_b => 'Stay in and recharge on your own';

  @override
  String get quiz_sn_prompt =>
      'A friend tells you about a new movie. You want to know…';

  @override
  String get quiz_sn_a => 'What happens and who\'s in it';

  @override
  String get quiz_sn_b => 'What it\'s trying to say';

  @override
  String get quiz_tf_prompt =>
      'A friend made a not-so-great decision and asks you about it. You…';

  @override
  String get quiz_tf_a => 'Point out what went wrong';

  @override
  String get quiz_tf_b => 'Look after their feelings first';

  @override
  String get quiz_jp_prompt => 'When you travel, you usually…';

  @override
  String get quiz_jp_a => 'Plan the itinerary ahead';

  @override
  String get quiz_jp_b => 'Decide when you get there';

  @override
  String get err_APPLE_LOGIN_UNAVAILABLE =>
      'Sign in with Apple isn\'t available yet.';

  @override
  String get err_GOOGLE_SIGN_IN_FAILED =>
      'Google sign-in didn\'t work. Please try again.';

  @override
  String get common_continue => 'Continue';

  @override
  String get common_retry => 'Try again';

  @override
  String get common_logout => 'Log out';

  @override
  String get login_google => 'Continue with Google';

  @override
  String get login_apple => 'Continue with Apple';

  @override
  String get login_apple_coming_soon => 'Sign in with Apple is coming soon.';

  @override
  String get login_dev_title => 'Developer login (dev only)';

  @override
  String get login_dev_email_label => 'Email';

  @override
  String get login_dev_submit => 'Log in';

  @override
  String onb_progress(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get onb_lang_title => 'What\'s your language?';

  @override
  String get onb_lang_hint =>
      'The app will use it, and your friends\' messages will be translated into it.';

  @override
  String get onb_mbti_title => 'What\'s your MBTI type?';

  @override
  String get onb_mbti_not_sure => 'I\'m not sure — take a quick quiz';

  @override
  String onb_quiz_progress(int n, int total) {
    return 'Question $n of $total';
  }

  @override
  String get onb_quiz_result_title => 'Your type';

  @override
  String get onb_quiz_result_hint =>
      'Doesn\'t feel right? Tap a letter to switch it.';

  @override
  String get onb_quiz_result_confirm => 'Use this type';

  @override
  String get onb_reveal_title => 'Meet your pet';

  @override
  String get onb_profile_title => 'About you';

  @override
  String get onb_nickname_label => 'Nickname';

  @override
  String get onb_nickname_hint => '1–20 characters';

  @override
  String get onb_nickname_err_empty => 'Please enter a nickname.';

  @override
  String get onb_nickname_err_too_long =>
      'Nickname can be at most 20 characters.';

  @override
  String get onb_nickname_err_invalid =>
      'Nickname contains characters that are not allowed.';

  @override
  String get onb_nickname_err_server =>
      'This nickname can\'t be used. Please try another one.';

  @override
  String get onb_field_invalid => 'Please check this.';

  @override
  String get onb_age_label => 'Age';

  @override
  String get onb_age_under13 => 'Under 13';

  @override
  String get onb_age_teen => '13–17';

  @override
  String get onb_age_adult => '18 or older';

  @override
  String get onb_submit => 'Finish';

  @override
  String get onb_too_young_title => 'Sorry, you can\'t use PetBridge yet';

  @override
  String get onb_too_young_body =>
      'PetBridge is for people aged 13 and over. We hope to see you when you\'re older!';

  @override
  String get home_tab_room => 'Room';

  @override
  String get home_tab_chat => 'Chat';

  @override
  String get home_tab_bag => 'Backpack';

  @override
  String get home_tab_me => 'Me';

  @override
  String get me_nickname => 'Nickname';

  @override
  String get me_mbti => 'MBTI';

  @override
  String get me_pet => 'Pet';

  @override
  String get err_CODE_INVALID => 'This code is invalid or no longer works.';

  @override
  String get err_ROOM_FULL => 'This room is already full.';

  @override
  String get err_ALREADY_MEMBER => 'You\'re already in this room.';

  @override
  String get err_AGE_RESTRICTED => 'Minors and adults can\'t share a room.';

  @override
  String get err_ROOM_LIMIT => 'You\'re already in 2 rooms. Leave one first.';

  @override
  String get err_CODE_COOLDOWN => 'Too many attempts. Please try again later.';

  @override
  String get err_ONBOARDING_REQUIRED => 'Please finish signing up first.';

  @override
  String get err_CODE_ISSUE_LIMIT => 'Can\'t create a code right now.';

  @override
  String get err_NOT_ROOM_OWNER => 'You\'re not the owner of this room.';

  @override
  String get err_OWNER_CANNOT_LEAVE =>
      'The owner can\'t leave their own room. Dissolve it from the manage page instead.';

  @override
  String get err_ROOM_NOT_FOUND => 'This room no longer exists.';

  @override
  String get room_title_mine => 'My room';

  @override
  String room_title_of(String name) {
    return '$name\'s room';
  }

  @override
  String get room_title_friend => 'A friend\'s room';

  @override
  String room_count(int count, int capacity) {
    return '$count/$capacity';
  }

  @override
  String get room_invite => 'Invite friends';

  @override
  String get room_join_button => 'Enter a code';

  @override
  String get room_solo_card =>
      'You\'re the only one here. Invite friends, or use a code to visit a friend\'s room.';

  @override
  String get room_seat_invite => '+ Invite';

  @override
  String get room_reconnecting => 'Reconnecting…';

  @override
  String get join_title => 'Enter invite code';

  @override
  String get join_hint => 'Enter the 8-character code a friend shared with you';

  @override
  String get join_paste => 'Paste';

  @override
  String get join_submit => 'Join room';

  @override
  String join_retry_in(String time) {
    return 'Too many tries. Try again in $time';
  }

  @override
  String get join_go_room => 'Go to room';

  @override
  String get join_success_title => 'Welcome in!';

  @override
  String join_success_body(String room) {
    return 'You joined $room';
  }

  @override
  String get join_reward_title => 'A gift for you';

  @override
  String get join_reward_body =>
      'Share it with friends so they can move into your room';

  @override
  String get join_share => 'Share';

  @override
  String get bag_title => 'Backpack';

  @override
  String get bag_join => 'Enter code';

  @override
  String get bag_status_unused => 'Unused';

  @override
  String get bag_status_used => 'Used';

  @override
  String get bag_status_expired => 'Expired';

  @override
  String get bag_status_void => 'Void';

  @override
  String bag_room_count(int count, int capacity) {
    return 'Room $count/$capacity';
  }

  @override
  String bag_days_left(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String bag_hours_left(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours left',
      one: '1 hour left',
    );
    return '$_temp0';
  }

  @override
  String get bag_expiring => 'Expiring soon';

  @override
  String get bag_share => 'Share';

  @override
  String get bag_regen => 'Generate code';

  @override
  String get bag_regen_full => 'Your room is full. Free up a seat first.';

  @override
  String bag_regen_remaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You can generate $count more today',
      one: 'You can generate 1 more today',
    );
    return '$_temp0';
  }

  @override
  String get bag_regen_none_left => 'No generations left today';

  @override
  String get bag_regen_done => 'New code generated';

  @override
  String get bag_empty => 'No codes yet';

  @override
  String get bag_regen_room_full => 'Your room is full';

  @override
  String get bag_regen_enough_unused =>
      'You already have enough unused codes. Share them first!';

  @override
  String get bag_regen_daily_limit => 'No generations left today';

  @override
  String get bag_regen_lifetime_limit =>
      'You\'ve reached the most codes you can generate';

  @override
  String get share_title => 'Share code';

  @override
  String get share_headline => 'Come visit my room!';

  @override
  String share_room_count(int count, int capacity) {
    return 'Room $count / $capacity';
  }

  @override
  String get share_save => 'Save to gallery';

  @override
  String get share_system => 'Share';

  @override
  String share_text(String code, String link) {
    return 'Come visit my room! Code $code $link';
  }

  @override
  String get share_saved => 'Saved to gallery';

  @override
  String get share_denied => 'Allow photo access to save the poster';

  @override
  String get share_unavailable => 'This code can no longer be shared';

  @override
  String get share_failed => 'Couldn\'t create the poster. Please try again.';

  @override
  String get manage_title => 'Manage room';

  @override
  String get manage_open => 'Manage room';

  @override
  String get manage_owner => 'Owner';

  @override
  String get manage_remove => 'Remove from room';

  @override
  String get manage_remove_confirm_title => 'Remove from room?';

  @override
  String manage_remove_confirm_body(String name) {
    return '$name will leave your room and won\'t be able to join again.';
  }

  @override
  String get manage_dissolve => 'Dissolve room';

  @override
  String get manage_dissolve_confirm_title => 'Dissolve your room?';

  @override
  String get manage_dissolve_confirm_body =>
      'Everyone will leave and unused invite codes will stop working. Your room stays, so you can invite new friends.';

  @override
  String get room_leave => 'Leave room';

  @override
  String get room_leave_confirm_title => 'Leave this room?';

  @override
  String get room_leave_confirm_body =>
      'You\'ll need a new invite code to join this room again.';

  @override
  String get common_cancel => 'Cancel';

  @override
  String get room_member_unknown => 'Friend';

  @override
  String get room_left_notice => 'You\'ve left this room';

  @override
  String get chat_notice_title => 'Room notices';

  @override
  String get chat_no_messages => 'No messages yet';

  @override
  String chat_preview_mine(String text) {
    return 'You: $text';
  }

  @override
  String chat_preview_from(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chat_solo_body => 'Invite friends to chat here';

  @override
  String get chat_notice_alone =>
      'You\'re alone here, so there\'s no one to notify';

  @override
  String chat_dm_hint(String name) {
    return 'Message $name';
  }

  @override
  String get chat_notice_hint => 'Post a notice to everyone';

  @override
  String get chat_send => 'Send';

  @override
  String get chat_me => 'You';

  @override
  String get chat_new_messages => 'New messages';

  @override
  String get chat_peer_left => 'They have left this room';

  @override
  String chat_too_long(int n) {
    return '$n over the limit';
  }

  @override
  String get chat_translating => 'Translating';

  @override
  String get chat_translation_failed => 'Can\'t translate right now';

  @override
  String get chat_view_polished => 'Polished';

  @override
  String get chat_view_translated => 'Translation';

  @override
  String get chat_view_original => 'Original';

  @override
  String get chat_polish_button => 'Polish with AI';

  @override
  String get chat_polishing => 'Polishing';

  @override
  String get chat_not_polished => 'Not polished';

  @override
  String get chat_polish_toggle => 'Polish';

  @override
  String get chat_polish_used_up => 'You\'ve used today\'s polishes';

  @override
  String get chat_sending => 'Sending';

  @override
  String get chat_queued => 'Waiting to send';

  @override
  String get chat_failed => 'Not sent. Tap to retry';

  @override
  String get chat_undelivered => 'Message couldn\'t be delivered';

  @override
  String get chat_delete_unsent => 'Delete';

  @override
  String get chat_dm_restricted =>
      'Minors and adults can\'t message each other';

  @override
  String get chat_rate_limited => 'You\'re sending too fast. Try again later';

  @override
  String get chat_notice_daily =>
      'You\'ve reached today\'s notices in this room. Try again tomorrow';

  @override
  String get err_QUOTA_daily => 'No polishes left today. Try again tomorrow';

  @override
  String get err_QUOTA_minute => 'Too many requests. Try again later';

  @override
  String get err_QUOTA_unavailable => 'Polishing is unavailable';

  @override
  String get room_checkin => 'Check in';

  @override
  String get room_checked_in => 'Checked in today';

  @override
  String room_checkin_gained(int n) {
    return 'House energy +$n';
  }

  @override
  String room_checkin_bonus(int n) {
    return 'Everyone checked in! House energy +$n';
  }

  @override
  String room_member_checked_in(String name) {
    return '$name checked in today';
  }

  @override
  String room_energy_semantics(int n, int m) {
    return 'House energy $n, next decoration at $m';
  }

  @override
  String room_energy_semantics_all(int n) {
    return 'House energy $n, all decorations unlocked';
  }

  @override
  String get decor_title => 'Decorations';

  @override
  String decor_header(int n, int m) {
    return 'House energy $n · next at $m';
  }

  @override
  String decor_header_all(int n) {
    return 'House energy $n · all decorations unlocked';
  }

  @override
  String decor_locked(int n) {
    return 'Unlocks at $n energy';
  }

  @override
  String get decor_unlocked_card => 'New decoration';

  @override
  String decor_unlocked_toast(String name) {
    return 'New decoration: $name';
  }

  @override
  String get decor_name_wall_clock => 'Wall clock';

  @override
  String get decor_name_picture_frame => 'Picture frame';

  @override
  String get decor_name_floor_lamp => 'Floor lamp';

  @override
  String get decor_name_string_lights => 'String lights';

  @override
  String get decor_name_potted_tree => 'Potted tree';

  @override
  String get decor_name_wall_map => 'World map';

  @override
  String get decor_name_woven_basket => 'Woven basket';

  @override
  String get decor_name_bookshelf => 'Bookshelf';

  @override
  String get decor_name_mailbox => 'Mailbox';

  @override
  String get decor_name_yarn_ball => 'Yarn ball';

  @override
  String get decor_name_record_player => 'Record player';

  @override
  String get decor_name_wind_chime => 'Wind chime';

  @override
  String get err_BLOCK_LIMIT =>
      'You\'ve blocked the maximum number of people. Unblock some first.';

  @override
  String get safety_report => 'Report';

  @override
  String get safety_report_message => 'Report this message';

  @override
  String get safety_block => 'Block';

  @override
  String get safety_unblock => 'Unblock';

  @override
  String safety_block_confirm_title(String name) {
    return 'Block $name?';
  }

  @override
  String get safety_block_confirm_body =>
      'You won\'t get each other\'s messages, and they won\'t be told. You stay in the same house.';

  @override
  String get safety_blocked_toast => 'Blocked';

  @override
  String get safety_unblocked_toast => 'Unblocked';

  @override
  String get safety_undo => 'Undo';

  @override
  String safety_report_title(String name) {
    return 'Report $name';
  }

  @override
  String get safety_report_with_message => '(with this message)';

  @override
  String get safety_someone => 'this user';

  @override
  String get safety_reason_harassment => 'Harassment';

  @override
  String get safety_reason_spam => 'Spam or scam';

  @override
  String get safety_reason_sexual => 'Sexual content';

  @override
  String get safety_reason_self_harm => 'Self-harm';

  @override
  String get safety_reason_minor_safety => 'Child safety';

  @override
  String get safety_reason_other => 'Other';

  @override
  String get safety_note_hint => 'Anything else? (optional)';

  @override
  String get safety_submit => 'Submit';

  @override
  String get safety_report_done_title => 'Report received';

  @override
  String get safety_report_done_ask =>
      'We\'ll look into it soon. Block them too? You won\'t get each other\'s messages, and they won\'t be told.';

  @override
  String get safety_report_done_body => 'We\'ll look into it soon.';

  @override
  String get safety_not_now => 'Not now';

  @override
  String get safety_report_daily_limit =>
      'You\'ve reached today\'s report limit. Try again tomorrow.';

  @override
  String get safety_blocked_bar =>
      'You blocked them. Neither of you gets the other\'s messages.';

  @override
  String get safety_blocked_preview => 'Blocked';

  @override
  String get settings_group_language => 'Language';

  @override
  String get settings_ui_language => 'App language';

  @override
  String get settings_native_language => 'Native language';

  @override
  String get settings_coming_soon => 'Coming soon';

  @override
  String get settings_group_safety => 'Safety & privacy';

  @override
  String get settings_blocked_list => 'Blocked users';

  @override
  String get settings_privacy => 'Privacy policy';

  @override
  String get settings_terms => 'Terms of service';

  @override
  String get settings_group_account => 'Account';

  @override
  String get settings_logout_confirm => 'Log out?';

  @override
  String get home_exit_title => 'Leaving already?';

  @override
  String get home_exit_body => 'I\'ll be right here waiting for you~';

  @override
  String get home_exit_stay => 'Stay a bit';

  @override
  String get home_exit_leave => 'See you soon';

  @override
  String get settings_delete_account => 'Delete account';

  @override
  String get settings_link_failed => 'Couldn\'t open the link';

  @override
  String get settings_blocked_empty => 'You haven\'t blocked anyone';

  @override
  String get account_delete_title => 'Delete your account?';

  @override
  String get account_delete_body =>
      'Log in again within 3 days to undo. After that your profile, pet and house are erased for good, and your own house is closed.';

  @override
  String get account_delete_confirm => 'Delete';

  @override
  String get account_think_again => 'Not yet';

  @override
  String get account_too_often => 'Too many tries. Please try again later.';

  @override
  String get account_deleted_notice =>
      'Your account is set to be deleted. Log in within 3 days to undo.';

  @override
  String get account_gone_notice =>
      'This account is disabled or set to be deleted.';

  @override
  String get account_erased_notice => 'Your account has been deleted.';

  @override
  String get account_comeback_title => 'Changed your mind?';

  @override
  String account_comeback_left(int days, int hours) {
    return 'Your account will be deleted in $days d $hours h';
  }

  @override
  String get account_comeback_under_hour =>
      'Your account will be deleted in under an hour';

  @override
  String get account_comeback_due => 'The deletion time has passed';

  @override
  String get account_restore => 'I\'m staying';

  @override
  String get account_leave => 'Really letting go?';

  @override
  String get account_leave_confirm =>
      'Leave now? The account is deleted when the 3 days are up.';

  @override
  String get account_welcome_back => 'Welcome back';

  @override
  String get room_leaving => 'leaving soon';

  @override
  String get chat_sender_deleted => 'Deleted user';

  @override
  String get share_card_expired => 'This code no longer works';

  @override
  String get share_pals => 'Already moved in';

  @override
  String share_slots_left(int n) {
    return '$n spots still open';
  }

  @override
  String share_room_count_left(int count, int capacity, int n) {
    return '$count/$capacity · $n spots left';
  }

  @override
  String login_consent_both(String terms, String privacy) {
    return 'By logging in you agree to the $terms and $privacy';
  }

  @override
  String login_consent_one(String doc) {
    return 'By logging in you agree to the $doc';
  }

  @override
  String get login_terms_link => 'Terms of Service';

  @override
  String get login_privacy_link => 'Privacy Policy';

  @override
  String err_NATIVE_LANG_COOLDOWN(String date) {
    return 'You changed your native language recently. You can change it again after $date.';
  }

  @override
  String get err_NATIVE_LANG_COOLDOWN_soon =>
      'You changed your native language recently. Please try again later.';

  @override
  String get settings_native_language_hint =>
      'Messages to you are translated into this language. You can change it once every 30 days.';

  @override
  String settings_native_language_next(String date) {
    return 'Can change again after $date';
  }

  @override
  String native_language_confirm_title(String lang) {
    return 'Change to $lang?';
  }

  @override
  String native_language_confirm_body(String lang) {
    return 'Messages you receive from now on will be translated into $lang. Earlier messages stay as they are. You can change it again in 30 days.';
  }

  @override
  String get native_language_confirm_ok => 'Change';

  @override
  String chat_view_original_lang(String lang) {
    return 'Original · $lang';
  }

  @override
  String get lang_name_en => 'English';

  @override
  String get lang_name_ja => 'Japanese';

  @override
  String get lang_name_ko => 'Korean';

  @override
  String get lang_name_zh_Hans => 'Simplified Chinese';

  @override
  String get lang_name_zh_Hant => 'Traditional Chinese';

  @override
  String get push_channel_name => 'Messages';

  @override
  String get push_prompt_title => 'Wake you when friends write?';

  @override
  String get push_prompt_body =>
      'We\'ll tell you when someone sends a letter, joins or checks in. Only who did what — never what the letter says.';

  @override
  String get push_prompt_ok => 'Sure';

  @override
  String get push_prompt_later => 'Not now';

  @override
  String banner_message(String name) {
    return '$name sent you a letter ✉️';
  }

  @override
  String banner_member_joined(String name) {
    return '$name joined your cabin 🏠';
  }

  @override
  String banner_checkin(String name) {
    return '$name checked in. Come join them ✨';
  }

  @override
  String banner_member_leaving(String name) {
    return '$name asked to delete their account and will leave the cabin in 3 days';
  }

  @override
  String banner_member_returned(String name) {
    return '$name changed their mind and is back in the cabin 🏠';
  }

  @override
  String get banner_someone => 'A friend';

  @override
  String get settings_title => 'Settings';

  @override
  String get settings_group_notifications => 'Notifications';

  @override
  String get settings_push => 'Push notifications';

  @override
  String get settings_push_blocked =>
      'Notifications for PetBridge are off in system settings';

  @override
  String get settings_push_open_system => 'Turn on in system settings ›';

  @override
  String get me_group_profile => 'Profile';

  @override
  String get me_age_band => 'Age';

  @override
  String get me_time_zone => 'Time zone';

  @override
  String get settings_export => 'Export my data';

  @override
  String get export_failed =>
      'The export didn\'t finish. Please try again later';

  @override
  String get export_hourly => 'Too many exports. Please try again in an hour';

  @override
  String get export_busy =>
      'Lots of people are exporting. Please try again later';

  @override
  String get widget_label => 'PetBridge cabin';

  @override
  String get widget_picker_desc => 'See who\'s in your cabin';

  @override
  String get widget_solo => 'Napping, waiting for a buddy';

  @override
  String widget_updated(String time) {
    return 'Updated $time';
  }

  @override
  String widget_letter_from(String name) {
    return '$name sent a letter';
  }

  @override
  String get widget_letter_hidden => 'You got a letter';

  @override
  String get widget_name_hidden => 'Buddy';

  @override
  String widget_room_count(String title, int count) {
    return '$title · $count';
  }

  @override
  String widget_room_summary(int online, int count) {
    return '$online online · $count total';
  }

  @override
  String widget_room_all_asleep(int count) {
    return 'All asleep · $count total';
  }

  @override
  String get widget_room_alone => 'Waiting for a buddy';

  @override
  String get widget_no_letter => 'No letters yet';

  @override
  String get widget_signed_out => 'Open PetBridge to sign in';

  @override
  String get settings_widget_privacy => 'Widget privacy mode';

  @override
  String get settings_widget_privacy_desc =>
      'Hide nicknames on the home screen widget';

  @override
  String get update_title => 'A new version is here';

  @override
  String get update_body =>
      'This version can no longer be used. Update to get back to your cabin.';

  @override
  String get update_button => 'Update';

  @override
  String get error_fallback_title => 'Something went wrong here';

  @override
  String get error_fallback_home => 'Back to home';

  @override
  String get settings_analytics => 'Share usage data';

  @override
  String get settings_analytics_desc =>
      'Helps us improve PetBridge. Never includes your chats.';

  @override
  String get chat_reply_daily =>
      'You\'ve reached today\'s replies in this room. Try again tomorrow';

  @override
  String get chat_reply_action => 'Reply';

  @override
  String get chat_reply_hint => 'Reply to the poster…';

  @override
  String chat_reply_view_all(int count) {
    return 'View all $count replies';
  }

  @override
  String get chat_replies_title => 'Replies';

  @override
  String get chat_notice_gone => 'This notice is no longer available';

  @override
  String get chat_reaction_add => 'Add a reaction';

  @override
  String get inbox_title => 'Notifications';

  @override
  String get inbox_read_all => 'Mark all read';

  @override
  String get inbox_empty => 'No notifications yet';

  @override
  String inbox_notice_new(String name) {
    return '$name posted a notice';
  }

  @override
  String inbox_notice_reply(String name) {
    return '$name replied to your notice';
  }

  @override
  String inbox_notice_reaction(String name) {
    return '$name reacted to your notice';
  }

  @override
  String inbox_notice_reaction_many(String name, int count, int others) {
    return '$name and $others others reacted to your notice';
  }

  @override
  String inbox_member_joined(String name) {
    return '$name joined the cabin 🏠';
  }

  @override
  String get inbox_kicked => 'You\'ve left the cabin';

  @override
  String get inbox_dissolved => 'The cabin was closed';

  @override
  String get inbox_code_void =>
      'The cabin is full, so your invite code no longer works';

  @override
  String inbox_checkin_nudge(String name) {
    return '$name checked in ✨';
  }

  @override
  String inbox_member_leaving(String name) {
    return '$name asked to delete their account and will leave in 3 days';
  }

  @override
  String inbox_member_returned(String name) {
    return '$name is back in the cabin 🏠';
  }
}
