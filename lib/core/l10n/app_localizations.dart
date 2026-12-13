import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('ko'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// App name; not translated.
  ///
  /// In en, this message translates to:
  /// **'PetBridge'**
  String get appTitle;

  /// Fallback for any error code without its own text.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get err_UNKNOWN;

  /// No connection, DNS failure or timeout.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Check your connection and try again.'**
  String get err_NETWORK;

  /// 503 NOT_READY: the server or a login provider is briefly unavailable; retrying later works.
  ///
  /// In en, this message translates to:
  /// **'The service is temporarily unavailable. Please try again in a moment.'**
  String get err_NOT_READY;

  /// Server rejected the submitted fields.
  ///
  /// In en, this message translates to:
  /// **'Some of the information isn\'t valid. Please check and try again.'**
  String get err_VALIDATION_FAILED;

  /// Server has no config for the chosen login provider.
  ///
  /// In en, this message translates to:
  /// **'This sign-in method isn\'t available right now.'**
  String get err_PROVIDER_NOT_CONFIGURED;

  /// Login refused because the account is disabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get err_ACCOUNT_DISABLED;

  /// Server rate limit hit.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get err_RATE_LIMITED;

  /// Display name of the lone_leopard pet.
  ///
  /// In en, this message translates to:
  /// **'Lone Leopard'**
  String get pet_lone_leopard_name;

  /// One- or two-sentence personality blurb for the lone_leopard pet, shown on the onboarding reveal page.
  ///
  /// In en, this message translates to:
  /// **'Quiet and far-sighted. Lone Leopard makes a plan, then sees it through on its own terms.'**
  String get pet_lone_leopard_intro;

  /// Display name of the leader_lion pet.
  ///
  /// In en, this message translates to:
  /// **'Leader Lion'**
  String get pet_leader_lion_name;

  /// One- or two-sentence personality blurb for the leader_lion pet, shown on the onboarding reveal page.
  ///
  /// In en, this message translates to:
  /// **'Bold and decisive. Leader Lion sets the direction and gets everyone moving.'**
  String get pet_leader_lion_intro;

  /// Display name of the thinker_owl pet.
  ///
  /// In en, this message translates to:
  /// **'Thinker Owl'**
  String get pet_thinker_owl_name;

  /// One- or two-sentence personality blurb for the thinker_owl pet, shown on the onboarding reveal page.
  ///
  /// In en, this message translates to:
  /// **'Curious and logical. Thinker Owl loves asking why and turning ideas over.'**
  String get pet_thinker_owl_intro;

  /// Display name of the clever_fox pet.
  ///
  /// In en, this message translates to:
  /// **'Clever Fox'**
  String get pet_clever_fox_name;

  /// One- or two-sentence personality blurb for the clever_fox pet, shown on the onboarding reveal page.
  ///
  /// In en, this message translates to:
  /// **'Quick-witted and playful. Clever Fox always has a new idea or a fun debate ready.'**
  String get pet_clever_fox_intro;

  /// Display name of the guardian_deer pet.
  ///
  /// In en, this message translates to:
  /// **'Guardian Deer'**
  String get pet_guardian_deer_name;

  /// One- or two-sentence personality blurb for the guardian_deer pet, shown on the onboarding reveal page.
  ///
  /// In en, this message translates to:
  /// **'Gentle and insightful. Guardian Deer quietly understands what others feel.'**
  String get pet_guardian_deer_intro;

  /// Display name of the guide_dolphin pet.
  ///
  /// In en, this message translates to:
  /// **'Guide Dolphin'**
  String get pet_guide_dolphin_name;

  /// One- or two-sentence personality blurb for the guide_dolphin pet, shown on the onboarding reveal page.
  ///
  /// In en, this message translates to:
  /// **'Warm and encouraging. Guide Dolphin brings people together and lifts them up.'**
  String get pet_guide_dolphin_intro;

  /// Display name of the healing_rabbit pet.
  ///
  /// In en, this message translates to:
  /// **'Healing Rabbit'**
  String get pet_healing_rabbit_name;

  /// One- or two-sentence personality blurb for the healing_rabbit pet, shown on the onboarding reveal page.
  ///
  /// In en, this message translates to:
  /// **'Kind and dreamy. Healing Rabbit listens closely and makes friends feel safe.'**
  String get pet_healing_rabbit_intro;

  /// Display name of the happy_shiba pet.
  ///
  /// In en, this message translates to:
  /// **'Happy Shiba'**
  String get pet_happy_shiba_name;

  /// One- or two-sentence personality blurb for the happy_shiba pet, shown on the onboarding reveal page.
  ///
  /// In en, this message translates to:
  /// **'Cheerful and full of ideas. Happy Shiba turns any day into an adventure.'**
  String get pet_happy_shiba_intro;

  /// Display name of the steady_beaver pet.
  ///
  /// In en, this message translates to:
  /// **'Steady Beaver'**
  String get pet_steady_beaver_name;

  /// One- or two-sentence personality blurb for the steady_beaver pet, shown on the onboarding reveal page.
  ///
  /// In en, this message translates to:
  /// **'Reliable and hardworking. Steady Beaver builds things carefully, one step at a time.'**
  String get pet_steady_beaver_intro;

  /// Display name of the order_sheepdog pet.
  ///
  /// In en, this message translates to:
  /// **'Order Sheepdog'**
  String get pet_order_sheepdog_name;

  /// One- or two-sentence personality blurb for the order_sheepdog pet, shown on the onboarding reveal page.
  ///
  /// In en, this message translates to:
  /// **'Organized and dependable. Order Sheepdog keeps everyone on track.'**
  String get pet_order_sheepdog_intro;

  /// Display name of the guardian_penguin pet.
  ///
  /// In en, this message translates to:
  /// **'Guardian Penguin'**
  String get pet_guardian_penguin_name;

  /// One- or two-sentence personality blurb for the guardian_penguin pet, shown on the onboarding reveal page.
  ///
  /// In en, this message translates to:
  /// **'Loyal and caring. Guardian Penguin remembers the little things that matter.'**
  String get pet_guardian_penguin_intro;

  /// Display name of the warm_otter pet.
  ///
  /// In en, this message translates to:
  /// **'Warm Otter'**
  String get pet_warm_otter_name;

  /// One- or two-sentence personality blurb for the warm_otter pet, shown on the onboarding reveal page.
  ///
  /// In en, this message translates to:
  /// **'Friendly and attentive. Warm Otter makes sure no one feels left out.'**
  String get pet_warm_otter_intro;

  /// Display name of the calm_blackcat pet.
  ///
  /// In en, this message translates to:
  /// **'Calm Black Cat'**
  String get pet_calm_blackcat_name;

  /// One- or two-sentence personality blurb for the calm_blackcat pet, shown on the onboarding reveal page.
  ///
  /// In en, this message translates to:
  /// **'Cool-headed and handy. Calm Black Cat stays steady and fixes what\'s broken.'**
  String get pet_calm_blackcat_intro;

  /// Display name of the daring_falcon pet.
  ///
  /// In en, this message translates to:
  /// **'Daring Falcon'**
  String get pet_daring_falcon_name;

  /// One- or two-sentence personality blurb for the daring_falcon pet, shown on the onboarding reveal page.
  ///
  /// In en, this message translates to:
  /// **'Energetic and fearless. Daring Falcon jumps in first and figures it out on the way.'**
  String get pet_daring_falcon_intro;

  /// Display name of the easygoing_alpaca pet.
  ///
  /// In en, this message translates to:
  /// **'Easygoing Alpaca'**
  String get pet_easygoing_alpaca_name;

  /// One- or two-sentence personality blurb for the easygoing_alpaca pet, shown on the onboarding reveal page.
  ///
  /// In en, this message translates to:
  /// **'Relaxed and artistic. Easygoing Alpaca enjoys the moment and notices beauty everywhere.'**
  String get pet_easygoing_alpaca_intro;

  /// Display name of the party_parrot pet.
  ///
  /// In en, this message translates to:
  /// **'Party Parrot'**
  String get pet_party_parrot_name;

  /// One- or two-sentence personality blurb for the party_parrot pet, shown on the onboarding reveal page.
  ///
  /// In en, this message translates to:
  /// **'Lively and fun. Party Parrot brings the energy wherever it goes.'**
  String get pet_party_parrot_intro;

  /// MBTI mini-quiz EI question.
  ///
  /// In en, this message translates to:
  /// **'After a busy week, on the weekend you\'d rather…'**
  String get quiz_ei_prompt;

  /// MBTI mini-quiz EI answer option A.
  ///
  /// In en, this message translates to:
  /// **'Go out with friends and have fun'**
  String get quiz_ei_a;

  /// MBTI mini-quiz EI answer option B.
  ///
  /// In en, this message translates to:
  /// **'Stay in and recharge on your own'**
  String get quiz_ei_b;

  /// MBTI mini-quiz SN question.
  ///
  /// In en, this message translates to:
  /// **'A friend tells you about a new movie. You want to know…'**
  String get quiz_sn_prompt;

  /// MBTI mini-quiz SN answer option A.
  ///
  /// In en, this message translates to:
  /// **'What happens and who\'s in it'**
  String get quiz_sn_a;

  /// MBTI mini-quiz SN answer option B.
  ///
  /// In en, this message translates to:
  /// **'What it\'s trying to say'**
  String get quiz_sn_b;

  /// MBTI mini-quiz TF question.
  ///
  /// In en, this message translates to:
  /// **'A friend made a not-so-great decision and asks you about it. You…'**
  String get quiz_tf_prompt;

  /// MBTI mini-quiz TF answer option A.
  ///
  /// In en, this message translates to:
  /// **'Point out what went wrong'**
  String get quiz_tf_a;

  /// MBTI mini-quiz TF answer option B.
  ///
  /// In en, this message translates to:
  /// **'Look after their feelings first'**
  String get quiz_tf_b;

  /// MBTI mini-quiz JP question.
  ///
  /// In en, this message translates to:
  /// **'When you travel, you usually…'**
  String get quiz_jp_prompt;

  /// MBTI mini-quiz JP answer option A.
  ///
  /// In en, this message translates to:
  /// **'Plan the itinerary ahead'**
  String get quiz_jp_a;

  /// MBTI mini-quiz JP answer option B.
  ///
  /// In en, this message translates to:
  /// **'Decide when you get there'**
  String get quiz_jp_b;

  /// Apple sign-in is not available yet.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple isn\'t available yet.'**
  String get err_APPLE_LOGIN_UNAVAILABLE;

  /// Google sign-in failed on the device (not a cancel).
  ///
  /// In en, this message translates to:
  /// **'Google sign-in didn\'t work. Please try again.'**
  String get err_GOOGLE_SIGN_IN_FAILED;

  /// Primary button to go to the next step.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get common_continue;

  /// Button to try a failed action again.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get common_retry;

  /// Log out button.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get common_logout;

  /// Google sign-in button on the login page.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get login_google;

  /// Apple sign-in button on the login page.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get login_apple;

  /// Snackbar when the Apple button is tapped but Apple sign-in is off.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple is coming soon.'**
  String get login_apple_coming_soon;

  /// Divider label above the developer email login (dev builds only).
  ///
  /// In en, this message translates to:
  /// **'Developer login (dev only)'**
  String get login_dev_title;

  /// Label of the developer login email field.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get login_dev_email_label;

  /// Button that logs in with the developer email.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get login_dev_submit;

  /// Onboarding app bar: current step of total.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String onb_progress(int step, int total);

  /// Onboarding step 1 title: pick your language.
  ///
  /// In en, this message translates to:
  /// **'What\'s your language?'**
  String get onb_lang_title;

  /// Explains that the chosen language is used for the UI and translations.
  ///
  /// In en, this message translates to:
  /// **'The app will use it, and your friends\' messages will be translated into it.'**
  String get onb_lang_hint;

  /// Onboarding step 2 title: pick your MBTI type.
  ///
  /// In en, this message translates to:
  /// **'What\'s your MBTI type?'**
  String get onb_mbti_title;

  /// Link to the 4-question quiz for users who do not know their type.
  ///
  /// In en, this message translates to:
  /// **'I\'m not sure — take a quick quiz'**
  String get onb_mbti_not_sure;

  /// Quiz page title: question n of total.
  ///
  /// In en, this message translates to:
  /// **'Question {n} of {total}'**
  String onb_quiz_progress(int n, int total);

  /// Quiz result page title.
  ///
  /// In en, this message translates to:
  /// **'Your type'**
  String get onb_quiz_result_title;

  /// Tells the user they can tap a letter to flip it.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t feel right? Tap a letter to switch it.'**
  String get onb_quiz_result_hint;

  /// Confirms the quiz result as the MBTI type.
  ///
  /// In en, this message translates to:
  /// **'Use this type'**
  String get onb_quiz_result_confirm;

  /// Onboarding step 3 title: the pet for your type.
  ///
  /// In en, this message translates to:
  /// **'Meet your pet'**
  String get onb_reveal_title;

  /// Onboarding step 4 title: nickname and age.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get onb_profile_title;

  /// Nickname field label.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get onb_nickname_label;

  /// Helper text under the nickname field.
  ///
  /// In en, this message translates to:
  /// **'1–20 characters'**
  String get onb_nickname_hint;

  /// Nickname is empty after trimming.
  ///
  /// In en, this message translates to:
  /// **'Please enter a nickname.'**
  String get onb_nickname_err_empty;

  /// Nickname is over 20 characters.
  ///
  /// In en, this message translates to:
  /// **'Nickname can be at most 20 characters.'**
  String get onb_nickname_err_too_long;

  /// Nickname has control characters.
  ///
  /// In en, this message translates to:
  /// **'Nickname contains characters that are not allowed.'**
  String get onb_nickname_err_invalid;

  /// Server rejected the nickname (VALIDATION_FAILED on nickname).
  ///
  /// In en, this message translates to:
  /// **'This nickname can\'t be used. Please try another one.'**
  String get onb_nickname_err_server;

  /// Server rejected this field (VALIDATION_FAILED).
  ///
  /// In en, this message translates to:
  /// **'Please check this.'**
  String get onb_field_invalid;

  /// Age section label.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get onb_age_label;

  /// Age choice: under 13.
  ///
  /// In en, this message translates to:
  /// **'Under 13'**
  String get onb_age_under13;

  /// Age choice: 13 to 17.
  ///
  /// In en, this message translates to:
  /// **'13–17'**
  String get onb_age_teen;

  /// Age choice: 18 or older.
  ///
  /// In en, this message translates to:
  /// **'18 or older'**
  String get onb_age_adult;

  /// Submits onboarding.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get onb_submit;

  /// Title of the page for users under 13.
  ///
  /// In en, this message translates to:
  /// **'Sorry, you can\'t use PetBridge yet'**
  String get onb_too_young_title;

  /// Explains the age limit to users under 13.
  ///
  /// In en, this message translates to:
  /// **'PetBridge is for people aged 13 and over. We hope to see you when you\'re older!'**
  String get onb_too_young_body;

  /// Home tab 1: the shared room.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get home_tab_room;

  /// Home tab 2: chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get home_tab_chat;

  /// Home tab 3: backpack / inventory.
  ///
  /// In en, this message translates to:
  /// **'Backpack'**
  String get home_tab_bag;

  /// Home tab 4: my profile.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get home_tab_me;

  /// Me tab row label: nickname.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get me_nickname;

  /// Me tab row label: MBTI type.
  ///
  /// In en, this message translates to:
  /// **'MBTI'**
  String get me_mbti;

  /// Me tab row label: pet.
  ///
  /// In en, this message translates to:
  /// **'Pet'**
  String get me_pet;

  /// Join code cannot be used (reason deliberately not given).
  ///
  /// In en, this message translates to:
  /// **'This code is invalid or no longer works.'**
  String get err_CODE_INVALID;

  /// Join refused: room full.
  ///
  /// In en, this message translates to:
  /// **'This room is already full.'**
  String get err_ROOM_FULL;

  /// Join refused: already a member.
  ///
  /// In en, this message translates to:
  /// **'You\'re already in this room.'**
  String get err_ALREADY_MEMBER;

  /// Join refused: age groups differ.
  ///
  /// In en, this message translates to:
  /// **'Minors and adults can\'t share a room.'**
  String get err_AGE_RESTRICTED;

  /// Join refused: in 2 rooms already.
  ///
  /// In en, this message translates to:
  /// **'You\'re already in 2 rooms. Leave one first.'**
  String get err_ROOM_LIMIT;

  /// Too many wrong codes; generic text when no countdown is shown.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please try again later.'**
  String get err_CODE_COOLDOWN;

  /// Action needs completed onboarding.
  ///
  /// In en, this message translates to:
  /// **'Please finish signing up first.'**
  String get err_ONBOARDING_REQUIRED;

  /// Code regeneration refused; generic text.
  ///
  /// In en, this message translates to:
  /// **'Can\'t create a code right now.'**
  String get err_CODE_ISSUE_LIMIT;

  /// Owner-only action refused; shown to a non-owner.
  ///
  /// In en, this message translates to:
  /// **'You\'re not the owner of this room.'**
  String get err_NOT_ROOM_OWNER;

  /// Owner tried to leave their own room.
  ///
  /// In en, this message translates to:
  /// **'The owner can\'t leave their own room. Dissolve it from the manage page instead.'**
  String get err_OWNER_CANNOT_LEAVE;

  /// The room is gone (dissolved or never joined).
  ///
  /// In en, this message translates to:
  /// **'This room no longer exists.'**
  String get err_ROOM_NOT_FOUND;

  /// Title of the user's own room.
  ///
  /// In en, this message translates to:
  /// **'My room'**
  String get room_title_mine;

  /// Title of someone else's room, named after its owner.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s room'**
  String room_title_of(String name);

  /// Title of someone else's room when the owner has no nickname.
  ///
  /// In en, this message translates to:
  /// **'A friend\'s room'**
  String get room_title_friend;

  /// Members over capacity.
  ///
  /// In en, this message translates to:
  /// **'{count}/{capacity}'**
  String room_count(int count, int capacity);

  /// Button to the backpack to share a code.
  ///
  /// In en, this message translates to:
  /// **'Invite friends'**
  String get room_invite;

  /// Opens the join page.
  ///
  /// In en, this message translates to:
  /// **'Enter a code'**
  String get room_join_button;

  /// Solo state card under the room scene: the user is alone in their own room.
  ///
  /// In en, this message translates to:
  /// **'You\'re the only one here. Invite friends, or use a code to visit a friend\'s room.'**
  String get room_solo_card;

  /// Label on an empty seat in the user's own room; opens the backpack to share a code.
  ///
  /// In en, this message translates to:
  /// **'+ Invite'**
  String get room_seat_invite;

  /// Pill shown while the realtime connection has been down for a few seconds.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get room_reconnecting;

  /// Join page app bar title
  ///
  /// In en, this message translates to:
  /// **'Enter invite code'**
  String get join_title;

  /// Join page explanation above the code field
  ///
  /// In en, this message translates to:
  /// **'Enter the 8-character code a friend shared with you'**
  String get join_hint;

  /// Button that pastes the clipboard into the code field
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get join_paste;

  /// Join page submit button
  ///
  /// In en, this message translates to:
  /// **'Join room'**
  String get join_submit;

  /// Cooldown message; time is mm:ss
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Try again in {time}'**
  String join_retry_in(String time);

  /// Button that opens the joined room in the room tab
  ///
  /// In en, this message translates to:
  /// **'Go to room'**
  String get join_go_room;

  /// Join success title
  ///
  /// In en, this message translates to:
  /// **'Welcome in!'**
  String get join_success_title;

  /// Join success body; room is a room title such as Hikari's room
  ///
  /// In en, this message translates to:
  /// **'You joined {room}'**
  String join_success_body(String room);

  /// Reward card title on the join success page
  ///
  /// In en, this message translates to:
  /// **'A gift for you'**
  String get join_reward_title;

  /// Reward card explanation
  ///
  /// In en, this message translates to:
  /// **'Share it with friends so they can move into your room'**
  String get join_reward_body;

  /// Button that opens the share page for the first reward code
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get join_share;

  /// Backpack tab app bar title
  ///
  /// In en, this message translates to:
  /// **'Backpack'**
  String get bag_title;

  /// Backpack app bar action that opens the join page
  ///
  /// In en, this message translates to:
  /// **'Enter code'**
  String get bag_join;

  /// Code status label
  ///
  /// In en, this message translates to:
  /// **'Unused'**
  String get bag_status_unused;

  /// Code status label
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get bag_status_used;

  /// Code status label
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get bag_status_expired;

  /// Code status label (room filled or dissolved)
  ///
  /// In en, this message translates to:
  /// **'Void'**
  String get bag_status_void;

  /// Current size of the room a code belongs to
  ///
  /// In en, this message translates to:
  /// **'Room {count}/{capacity}'**
  String bag_room_count(int count, int capacity);

  /// Validity left on an unused code, one day or more
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day left} other{{days} days left}}'**
  String bag_days_left(int days);

  /// Validity left on an unused code, under a day
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{1 hour left} other{{hours} hours left}}'**
  String bag_hours_left(int hours);

  /// Validity left on an unused code, under an hour
  ///
  /// In en, this message translates to:
  /// **'Expiring soon'**
  String get bag_expiring;

  /// Share button on an unused code
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get bag_share;

  /// Button that issues a new code for the user's own room
  ///
  /// In en, this message translates to:
  /// **'Generate code'**
  String get bag_regen;

  /// Hint under a disabled generate button when the own room is full
  ///
  /// In en, this message translates to:
  /// **'Your room is full. Free up a seat first.'**
  String get bag_regen_full;

  /// Generations left today
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You can generate 1 more today} other{You can generate {count} more today}}'**
  String bag_regen_remaining(int count);

  /// Hint when no generations are left today
  ///
  /// In en, this message translates to:
  /// **'No generations left today'**
  String get bag_regen_none_left;

  /// SnackBar after generating a code
  ///
  /// In en, this message translates to:
  /// **'New code generated'**
  String get bag_regen_done;

  /// Empty backpack
  ///
  /// In en, this message translates to:
  /// **'No codes yet'**
  String get bag_empty;

  /// Generate refused: room full
  ///
  /// In en, this message translates to:
  /// **'Your room is full'**
  String get bag_regen_room_full;

  /// Generate refused: enough unused codes
  ///
  /// In en, this message translates to:
  /// **'You already have enough unused codes. Share them first!'**
  String get bag_regen_enough_unused;

  /// Generate refused: daily limit
  ///
  /// In en, this message translates to:
  /// **'No generations left today'**
  String get bag_regen_daily_limit;

  /// Generate refused: lifetime limit
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the most codes you can generate'**
  String get bag_regen_lifetime_limit;

  /// Share page app bar title
  ///
  /// In en, this message translates to:
  /// **'Share code'**
  String get share_title;

  /// Poster headline
  ///
  /// In en, this message translates to:
  /// **'Come visit my room!'**
  String get share_headline;

  /// Room size on the poster
  ///
  /// In en, this message translates to:
  /// **'Room {count} / {capacity}'**
  String share_room_count(int count, int capacity);

  /// Button that saves the poster to the gallery
  ///
  /// In en, this message translates to:
  /// **'Save to gallery'**
  String get share_save;

  /// Button that opens the system share sheet
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share_system;

  /// Text sent with the shared poster; code is XXXX-XXXX
  ///
  /// In en, this message translates to:
  /// **'Come visit my room! Code {code} {link}'**
  String share_text(String code, String link);

  /// SnackBar after saving the poster
  ///
  /// In en, this message translates to:
  /// **'Saved to gallery'**
  String get share_saved;

  /// SnackBar when gallery permission is denied
  ///
  /// In en, this message translates to:
  /// **'Allow photo access to save the poster'**
  String get share_denied;

  /// Share page when the code is unknown or not unused
  ///
  /// In en, this message translates to:
  /// **'This code can no longer be shared'**
  String get share_unavailable;

  /// SnackBar when capturing, saving or sharing the poster fails
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the poster. Please try again.'**
  String get share_failed;

  /// App bar title of the room manage page.
  ///
  /// In en, this message translates to:
  /// **'Manage room'**
  String get manage_title;

  /// Room menu item (own room) that opens the manage page.
  ///
  /// In en, this message translates to:
  /// **'Manage room'**
  String get manage_open;

  /// Badge next to the owner in the manage page member list.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get manage_owner;

  /// Action to remove a member from the user's own room.
  ///
  /// In en, this message translates to:
  /// **'Remove from room'**
  String get manage_remove;

  /// Title of the confirm dialog before removing a member.
  ///
  /// In en, this message translates to:
  /// **'Remove from room?'**
  String get manage_remove_confirm_title;

  /// Body of the confirm dialog before removing a member; says they cannot join again.
  ///
  /// In en, this message translates to:
  /// **'{name} will leave your room and won\'t be able to join again.'**
  String manage_remove_confirm_body(String name);

  /// Button that dissolves the user's own room.
  ///
  /// In en, this message translates to:
  /// **'Dissolve room'**
  String get manage_dissolve;

  /// Title of the confirm dialog before dissolving the room.
  ///
  /// In en, this message translates to:
  /// **'Dissolve your room?'**
  String get manage_dissolve_confirm_title;

  /// Body of the dissolve confirm: everyone leaves, unused codes stop working, the room stays.
  ///
  /// In en, this message translates to:
  /// **'Everyone will leave and unused invite codes will stop working. Your room stays, so you can invite new friends.'**
  String get manage_dissolve_confirm_body;

  /// Room menu item (friend's room) that leaves it.
  ///
  /// In en, this message translates to:
  /// **'Leave room'**
  String get room_leave;

  /// Title of the confirm dialog before leaving a room.
  ///
  /// In en, this message translates to:
  /// **'Leave this room?'**
  String get room_leave_confirm_title;

  /// Body of the confirm dialog before leaving a room.
  ///
  /// In en, this message translates to:
  /// **'You\'ll need a new invite code to join this room again.'**
  String get room_leave_confirm_body;

  /// Cancel button of confirm dialogs.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get common_cancel;

  /// Name shown for a room member with no nickname and no known pet.
  ///
  /// In en, this message translates to:
  /// **'Friend'**
  String get room_member_unknown;

  /// Snackbar when the user was removed from a room or it was dissolved.
  ///
  /// In en, this message translates to:
  /// **'You\'ve left this room'**
  String get room_left_notice;

  /// Title of the room notice board, in the chat list and on its page.
  ///
  /// In en, this message translates to:
  /// **'Room notices'**
  String get chat_notice_title;

  /// Preview of a conversation with no messages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get chat_no_messages;

  /// Chat list preview of a message the user sent.
  ///
  /// In en, this message translates to:
  /// **'You: {text}'**
  String chat_preview_mine(String text);

  /// Chat list preview of a room notice someone else posted.
  ///
  /// In en, this message translates to:
  /// **'{name}: {text}'**
  String chat_preview_from(String name, String text);

  /// Chat tab body when the user is alone in the room.
  ///
  /// In en, this message translates to:
  /// **'Invite friends to chat here'**
  String get chat_solo_body;

  /// Room notice page while the user is alone in the room and cannot post.
  ///
  /// In en, this message translates to:
  /// **'You\'re alone here, so there\'s no one to notify'**
  String get chat_notice_alone;

  /// Hint of the direct message input.
  ///
  /// In en, this message translates to:
  /// **'Message {name}'**
  String chat_dm_hint(String name);

  /// Hint of the room notice input.
  ///
  /// In en, this message translates to:
  /// **'Post a notice to everyone'**
  String get chat_notice_hint;

  /// Send button of the chat inputs.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chat_send;

  /// Sender label on the user's own room notices.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get chat_me;

  /// Pill that jumps to the newest message while scrolled up.
  ///
  /// In en, this message translates to:
  /// **'New messages'**
  String get chat_new_messages;

  /// Direct message page after the other member left the room; also on a message refused for that.
  ///
  /// In en, this message translates to:
  /// **'They have left this room'**
  String get chat_peer_left;

  /// Counter under the input when the text is too long; n is how many characters over.
  ///
  /// In en, this message translates to:
  /// **'{n} over the limit'**
  String chat_too_long(int n);

  /// Label on a message card while its translation is pending.
  ///
  /// In en, this message translates to:
  /// **'Translating'**
  String get chat_translating;

  /// Label on a message card whose translation failed; the original is shown.
  ///
  /// In en, this message translates to:
  /// **'Can\'t translate right now'**
  String get chat_translation_failed;

  /// Message card view switch: the polished text.
  ///
  /// In en, this message translates to:
  /// **'Polished'**
  String get chat_view_polished;

  /// Message card view switch: the translation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get chat_view_translated;

  /// Message card view switch: the original text.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get chat_view_original;

  /// Button on a received message card that asks for an AI polish.
  ///
  /// In en, this message translates to:
  /// **'Polish with AI'**
  String get chat_polish_button;

  /// Label on a message card while its polish is pending.
  ///
  /// In en, this message translates to:
  /// **'Polishing'**
  String get chat_polishing;

  /// Label on a message card whose polish fell back to the translation.
  ///
  /// In en, this message translates to:
  /// **'Not polished'**
  String get chat_not_polished;

  /// Switch in the input that asks for polish on the message to send.
  ///
  /// In en, this message translates to:
  /// **'Polish'**
  String get chat_polish_toggle;

  /// Shown when a message was sent without the polish it asked for, and on a disabled polish control.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used today\'s polishes'**
  String get chat_polish_used_up;

  /// State under the user's own message while it is being sent.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get chat_sending;

  /// State under the user's own message waiting to be sent.
  ///
  /// In en, this message translates to:
  /// **'Waiting to send'**
  String get chat_queued;

  /// State under the user's own message that failed and can be retried.
  ///
  /// In en, this message translates to:
  /// **'Not sent. Tap to retry'**
  String get chat_failed;

  /// CONTENT_BLOCKED on a message: not retryable, no reason given.
  ///
  /// In en, this message translates to:
  /// **'Message couldn\'t be delivered'**
  String get chat_undelivered;

  /// Deletes a message that was never sent.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get chat_delete_unsent;

  /// AGE_RESTRICTED on a direct message.
  ///
  /// In en, this message translates to:
  /// **'Minors and adults can\'t message each other'**
  String get chat_dm_restricted;

  /// RATE_LIMITED on a message, without a reason.
  ///
  /// In en, this message translates to:
  /// **'You\'re sending too fast. Try again later'**
  String get chat_rate_limited;

  /// RATE_LIMITED on a room notice with reason notice_daily.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached today\'s notices in this room. Try again tomorrow'**
  String get chat_notice_daily;

  /// QUOTA_EXCEEDED with reason daily_quota.
  ///
  /// In en, this message translates to:
  /// **'No polishes left today. Try again tomorrow'**
  String get err_QUOTA_daily;

  /// QUOTA_EXCEEDED with reason minute_limit.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Try again later'**
  String get err_QUOTA_minute;

  /// QUOTA_EXCEEDED with reason global_budget or disabled, or no known reason.
  ///
  /// In en, this message translates to:
  /// **'Polishing is unavailable'**
  String get err_QUOTA_unavailable;

  /// Check-in button in the room energy row.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get room_checkin;

  /// Disabled check-in button after checking in today.
  ///
  /// In en, this message translates to:
  /// **'Checked in today'**
  String get room_checked_in;

  /// Snackbar after the user checks in.
  ///
  /// In en, this message translates to:
  /// **'House energy +{n}'**
  String room_checkin_gained(int n);

  /// Snackbar when the everyone-checked-in bonus is granted.
  ///
  /// In en, this message translates to:
  /// **'Everyone checked in! House energy +{n}'**
  String room_checkin_bonus(int n);

  /// Screen reader label of the tick over a pet.
  ///
  /// In en, this message translates to:
  /// **'{name} checked in today'**
  String room_member_checked_in(String name);

  /// Screen reader label of the energy bar.
  ///
  /// In en, this message translates to:
  /// **'House energy {n}, next decoration at {m}'**
  String room_energy_semantics(int n, int m);

  /// Screen reader label of the energy bar once everything is unlocked.
  ///
  /// In en, this message translates to:
  /// **'House energy {n}, all decorations unlocked'**
  String room_energy_semantics_all(int n);

  /// Title of the decorations page.
  ///
  /// In en, this message translates to:
  /// **'Decorations'**
  String get decor_title;

  /// Line at the top of the decorations page.
  ///
  /// In en, this message translates to:
  /// **'House energy {n} · next at {m}'**
  String decor_header(int n, int m);

  /// Top line of the decorations page once everything is unlocked.
  ///
  /// In en, this message translates to:
  /// **'House energy {n} · all decorations unlocked'**
  String decor_header_all(int n);

  /// Under a locked decoration.
  ///
  /// In en, this message translates to:
  /// **'Unlocks at {n} energy'**
  String decor_locked(int n);

  /// Small line on the unlock card.
  ///
  /// In en, this message translates to:
  /// **'New decoration'**
  String get decor_unlocked_card;

  /// Snackbar for an unlock when animations are off.
  ///
  /// In en, this message translates to:
  /// **'New decoration: {name}'**
  String decor_unlocked_toast(String name);

  /// Name of the wall_clock decoration.
  ///
  /// In en, this message translates to:
  /// **'Wall clock'**
  String get decor_name_wall_clock;

  /// Name of the picture_frame decoration.
  ///
  /// In en, this message translates to:
  /// **'Picture frame'**
  String get decor_name_picture_frame;

  /// Name of the floor_lamp decoration.
  ///
  /// In en, this message translates to:
  /// **'Floor lamp'**
  String get decor_name_floor_lamp;

  /// Name of the string_lights decoration.
  ///
  /// In en, this message translates to:
  /// **'String lights'**
  String get decor_name_string_lights;

  /// Name of the potted_tree decoration.
  ///
  /// In en, this message translates to:
  /// **'Potted tree'**
  String get decor_name_potted_tree;

  /// Name of the wall_map decoration.
  ///
  /// In en, this message translates to:
  /// **'World map'**
  String get decor_name_wall_map;

  /// Name of the woven_basket decoration.
  ///
  /// In en, this message translates to:
  /// **'Woven basket'**
  String get decor_name_woven_basket;

  /// Name of the bookshelf decoration.
  ///
  /// In en, this message translates to:
  /// **'Bookshelf'**
  String get decor_name_bookshelf;

  /// Name of the mailbox decoration.
  ///
  /// In en, this message translates to:
  /// **'Mailbox'**
  String get decor_name_mailbox;

  /// Name of the yarn_ball decoration.
  ///
  /// In en, this message translates to:
  /// **'Yarn ball'**
  String get decor_name_yarn_ball;

  /// Name of the record_player decoration.
  ///
  /// In en, this message translates to:
  /// **'Record player'**
  String get decor_name_record_player;

  /// Name of the wind_chime decoration.
  ///
  /// In en, this message translates to:
  /// **'Wind chime'**
  String get decor_name_wind_chime;

  /// 409 BLOCK_LIMIT: 500 people already blocked.
  ///
  /// In en, this message translates to:
  /// **'You\'ve blocked the maximum number of people. Unblock some first.'**
  String get err_BLOCK_LIMIT;

  /// Menu row: report this person.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get safety_report;

  /// Menu row: report the long-pressed message.
  ///
  /// In en, this message translates to:
  /// **'Report this message'**
  String get safety_report_message;

  /// Menu row: block this person.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get safety_block;

  /// Menu row or button: unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get safety_unblock;

  /// Confirm dialog title before blocking.
  ///
  /// In en, this message translates to:
  /// **'Block {name}?'**
  String safety_block_confirm_title(String name);

  /// Confirm dialog body before blocking.
  ///
  /// In en, this message translates to:
  /// **'You won\'t get each other\'s messages, and they won\'t be told. You stay in the same house.'**
  String get safety_block_confirm_body;

  /// Snack bar after blocking.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get safety_blocked_toast;

  /// Snack bar after unblocking.
  ///
  /// In en, this message translates to:
  /// **'Unblocked'**
  String get safety_unblocked_toast;

  /// Snack bar action that undoes an unblock.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get safety_undo;

  /// Report page header.
  ///
  /// In en, this message translates to:
  /// **'Report {name}'**
  String safety_report_title(String name);

  /// Shown under the report header when a message is attached.
  ///
  /// In en, this message translates to:
  /// **'(with this message)'**
  String get safety_report_with_message;

  /// Name used in the report header when the person is unknown.
  ///
  /// In en, this message translates to:
  /// **'this user'**
  String get safety_someone;

  /// Report reason harassment.
  ///
  /// In en, this message translates to:
  /// **'Harassment'**
  String get safety_reason_harassment;

  /// Report reason spam.
  ///
  /// In en, this message translates to:
  /// **'Spam or scam'**
  String get safety_reason_spam;

  /// Report reason sexual.
  ///
  /// In en, this message translates to:
  /// **'Sexual content'**
  String get safety_reason_sexual;

  /// Report reason self_harm.
  ///
  /// In en, this message translates to:
  /// **'Self-harm'**
  String get safety_reason_self_harm;

  /// Report reason minor_safety.
  ///
  /// In en, this message translates to:
  /// **'Child safety'**
  String get safety_reason_minor_safety;

  /// Report reason other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get safety_reason_other;

  /// Hint of the optional report note.
  ///
  /// In en, this message translates to:
  /// **'Anything else? (optional)'**
  String get safety_note_hint;

  /// Report submit button.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get safety_submit;

  /// Dialog title after a report.
  ///
  /// In en, this message translates to:
  /// **'Report received'**
  String get safety_report_done_title;

  /// Dialog body after a report, offering to block.
  ///
  /// In en, this message translates to:
  /// **'We\'ll look into it soon. Block them too? You won\'t get each other\'s messages, and they won\'t be told.'**
  String get safety_report_done_ask;

  /// Dialog body after reporting someone already blocked.
  ///
  /// In en, this message translates to:
  /// **'We\'ll look into it soon.'**
  String get safety_report_done_body;

  /// Declines blocking after a report.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get safety_not_now;

  /// 429 on POST /reports.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached today\'s report limit. Try again tomorrow.'**
  String get safety_report_daily_limit;

  /// Replaces the DM input while the peer is blocked.
  ///
  /// In en, this message translates to:
  /// **'You blocked them. Neither of you gets the other\'s messages.'**
  String get safety_blocked_bar;

  /// Conversation list preview for a blocked person.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get safety_blocked_preview;

  /// Settings group.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settings_group_language;

  /// Settings row.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get settings_ui_language;

  /// Settings row (read only for now).
  ///
  /// In en, this message translates to:
  /// **'Native language'**
  String get settings_native_language;

  /// Grey note on the native language row.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get settings_coming_soon;

  /// Settings group.
  ///
  /// In en, this message translates to:
  /// **'Safety & privacy'**
  String get settings_group_safety;

  /// Settings row and page title.
  ///
  /// In en, this message translates to:
  /// **'Blocked users'**
  String get settings_blocked_list;

  /// Settings row.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settings_privacy;

  /// Settings row.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get settings_terms;

  /// Settings group.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settings_group_account;

  /// Logout confirm dialog title.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get settings_logout_confirm;

  /// Exit dialog title, said by the user's pet; shown when Back on a home tab would leave the app.
  ///
  /// In en, this message translates to:
  /// **'Leaving already?'**
  String get home_exit_title;

  /// Exit dialog line under the title, said by the pet.
  ///
  /// In en, this message translates to:
  /// **'I\'ll be right here waiting for you~'**
  String get home_exit_body;

  /// Exit dialog button that keeps the app open.
  ///
  /// In en, this message translates to:
  /// **'Stay a bit'**
  String get home_exit_stay;

  /// Exit dialog button that closes the app.
  ///
  /// In en, this message translates to:
  /// **'See you soon'**
  String get home_exit_leave;

  /// Settings row (red).
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settings_delete_account;

  /// Snack bar when an external link fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the link'**
  String get settings_link_failed;

  /// Empty block list.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t blocked anyone'**
  String get settings_blocked_empty;

  /// Delete account dialog title.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get account_delete_title;

  /// Delete account dialog body.
  ///
  /// In en, this message translates to:
  /// **'Log in again within 3 days to undo. After that your profile, pet and house are erased for good, and your own house is closed.'**
  String get account_delete_body;

  /// Red confirm button.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get account_delete_confirm;

  /// Cancels account deletion.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get account_think_again;

  /// 429 on DELETE /me or POST /me/restore.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Please try again later.'**
  String get account_too_often;

  /// Login page notice after deletion was requested.
  ///
  /// In en, this message translates to:
  /// **'Your account is set to be deleted. Log in within 3 days to undo.'**
  String get account_deleted_notice;

  /// Login page notice after a 4403 close.
  ///
  /// In en, this message translates to:
  /// **'This account is disabled or set to be deleted.'**
  String get account_gone_notice;

  /// Login page notice when restore came too late.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get account_erased_notice;

  /// Come-back page title.
  ///
  /// In en, this message translates to:
  /// **'Changed your mind?'**
  String get account_comeback_title;

  /// Come-back countdown.
  ///
  /// In en, this message translates to:
  /// **'Your account will be deleted in {days} d {hours} h'**
  String account_comeback_left(int days, int hours);

  /// Come-back countdown under an hour.
  ///
  /// In en, this message translates to:
  /// **'Your account will be deleted in under an hour'**
  String get account_comeback_under_hour;

  /// Come-back countdown at zero.
  ///
  /// In en, this message translates to:
  /// **'The deletion time has passed'**
  String get account_comeback_due;

  /// Come-back primary button.
  ///
  /// In en, this message translates to:
  /// **'I\'m staying'**
  String get account_restore;

  /// Come-back secondary button.
  ///
  /// In en, this message translates to:
  /// **'Really letting go?'**
  String get account_leave;

  /// Confirm before leaving the come-back page.
  ///
  /// In en, this message translates to:
  /// **'Leave now? The account is deleted when the 3 days are up.'**
  String get account_leave_confirm;

  /// Snack bar after a restore.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get account_welcome_back;

  /// Nameplate tag for a member in the deletion grace period.
  ///
  /// In en, this message translates to:
  /// **'leaving soon'**
  String get room_leaving;

  /// Name of a sender whose account was erased (TRD 11.7).
  ///
  /// In en, this message translates to:
  /// **'Deleted user'**
  String get chat_sender_deleted;

  /// Share page when the code is not usable.
  ///
  /// In en, this message translates to:
  /// **'This code no longer works'**
  String get share_card_expired;

  /// Poster caption under the roommates row.
  ///
  /// In en, this message translates to:
  /// **'Already moved in'**
  String get share_pals;

  /// Poster caption when nobody else is in.
  ///
  /// In en, this message translates to:
  /// **'{n} spots still open'**
  String share_slots_left(int n);

  /// Poster room fill.
  ///
  /// In en, this message translates to:
  /// **'{count}/{capacity} · {n} spots left'**
  String share_room_count_left(int count, int capacity, int n);

  /// Login consent line with both links; the placeholders are the link texts.
  ///
  /// In en, this message translates to:
  /// **'By logging in you agree to the {terms} and {privacy}'**
  String login_consent_both(String terms, String privacy);

  /// Login consent line with one link.
  ///
  /// In en, this message translates to:
  /// **'By logging in you agree to the {doc}'**
  String login_consent_one(String doc);

  /// Link text in the consent line.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get login_terms_link;

  /// Link text in the consent line.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get login_privacy_link;

  /// Native language changed within the last 30 days; date is when it may change again.
  ///
  /// In en, this message translates to:
  /// **'You changed your native language recently. You can change it again after {date}.'**
  String err_NATIVE_LANG_COOLDOWN(String date);

  /// Native language cooldown when the server gave no date.
  ///
  /// In en, this message translates to:
  /// **'You changed your native language recently. Please try again later.'**
  String get err_NATIVE_LANG_COOLDOWN_soon;

  /// Footnote on the native language page.
  ///
  /// In en, this message translates to:
  /// **'Messages to you are translated into this language. You can change it once every 30 days.'**
  String get settings_native_language_hint;

  /// Native language is in its 30-day cooldown.
  ///
  /// In en, this message translates to:
  /// **'Can change again after {date}'**
  String settings_native_language_next(String date);

  /// Confirm changing the native language.
  ///
  /// In en, this message translates to:
  /// **'Change to {lang}?'**
  String native_language_confirm_title(String lang);

  /// Body of the native language confirm dialog.
  ///
  /// In en, this message translates to:
  /// **'Messages you receive from now on will be translated into {lang}. Earlier messages stay as they are. You can change it again in 30 days.'**
  String native_language_confirm_body(String lang);

  /// Confirm button.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get native_language_confirm_ok;

  /// Card view switch: the original, naming its language.
  ///
  /// In en, this message translates to:
  /// **'Original · {lang}'**
  String chat_view_original_lang(String lang);

  /// Name of a language, written in the UI language.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get lang_name_en;

  /// Name of a language, written in the UI language.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get lang_name_ja;

  /// Name of a language, written in the UI language.
  ///
  /// In en, this message translates to:
  /// **'Korean'**
  String get lang_name_ko;

  /// Name of a language, written in the UI language.
  ///
  /// In en, this message translates to:
  /// **'Simplified Chinese'**
  String get lang_name_zh_Hans;

  /// Name of a language, written in the UI language.
  ///
  /// In en, this message translates to:
  /// **'Traditional Chinese'**
  String get lang_name_zh_Hant;

  /// Name of the Android notification channel for all pushes.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get push_channel_name;

  /// Title of the in-app explainer shown before the system notification prompt.
  ///
  /// In en, this message translates to:
  /// **'Wake you when friends write?'**
  String get push_prompt_title;

  /// Body of the push explainer: what notifications say and that letters are never shown.
  ///
  /// In en, this message translates to:
  /// **'We\'ll tell you when someone sends a letter, joins or checks in. Only who did what — never what the letter says.'**
  String get push_prompt_body;

  /// Accept button of the push explainer; then the system prompt shows.
  ///
  /// In en, this message translates to:
  /// **'Sure'**
  String get push_prompt_ok;

  /// Decline button of the push explainer.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get push_prompt_later;

  /// In-app banner: someone sent the user a letter. Same text as the backend push (backend TRD 7.7).
  ///
  /// In en, this message translates to:
  /// **'{name} sent you a letter ✉️'**
  String banner_message(String name);

  /// In-app banner: someone joined the room. Same text as the backend push.
  ///
  /// In en, this message translates to:
  /// **'{name} joined your cabin 🏠'**
  String banner_member_joined(String name);

  /// In-app banner: someone checked in and the user has not today. Same text as the backend push.
  ///
  /// In en, this message translates to:
  /// **'{name} checked in. Come join them ✨'**
  String banner_checkin(String name);

  /// In-app banner: a member asked to delete their account. Same text as the backend push.
  ///
  /// In en, this message translates to:
  /// **'{name} asked to delete their account and will leave the cabin in 3 days'**
  String banner_member_leaving(String name);

  /// In-app banner: a member cancelled their account deletion. Same text as the backend push.
  ///
  /// In en, this message translates to:
  /// **'{name} changed their mind and is back in the cabin 🏠'**
  String banner_member_returned(String name);

  /// Name used in a banner when the person's nickname is missing.
  ///
  /// In en, this message translates to:
  /// **'A friend'**
  String get banner_someone;

  /// Title of the settings page, and tooltip of the gear on the Me tab.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings_title;

  /// Settings group heading for notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settings_group_notifications;

  /// Switch row: receive push notifications on this phone.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get settings_push;

  /// Under the push switch when the system blocks the app's notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications for PetBridge are off in system settings'**
  String get settings_push_blocked;

  /// Link under the push switch that opens the system settings.
  ///
  /// In en, this message translates to:
  /// **'Turn on in system settings ›'**
  String get settings_push_open_system;

  /// Me tab group heading for the user's profile rows.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get me_group_profile;

  /// Me tab row: the user's age band (read only).
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get me_age_band;

  /// Me tab row: the user's time zone (read only, IANA name).
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get me_time_zone;

  /// Settings row (and come-back page link): download the user's data as a file.
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get settings_export;

  /// Snackbar: the export download failed or was cut off.
  ///
  /// In en, this message translates to:
  /// **'The export didn\'t finish. Please try again later'**
  String get export_failed;

  /// Snackbar: more than 3 exports in an hour (429 export_hourly).
  ///
  /// In en, this message translates to:
  /// **'Too many exports. Please try again in an hour'**
  String get export_hourly;

  /// Snackbar: too many exports running across the service (503 NOT_READY).
  ///
  /// In en, this message translates to:
  /// **'Lots of people are exporting. Please try again later'**
  String get export_busy;

  /// Name of the home screen widget in the system widget picker.
  ///
  /// In en, this message translates to:
  /// **'PetBridge cabin'**
  String get widget_label;

  /// Description of the widget in the system widget picker.
  ///
  /// In en, this message translates to:
  /// **'See who\'s in your cabin'**
  String get widget_picker_desc;

  /// Widget: the user has no buddy in their room yet.
  ///
  /// In en, this message translates to:
  /// **'Napping, waiting for a buddy'**
  String get widget_solo;

  /// Widget: when its data was last fetched, e.g. 7:02.
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String widget_updated(String time);

  /// Widget: the newest letter's sender. Never the letter's text.
  ///
  /// In en, this message translates to:
  /// **'{name} sent a letter'**
  String widget_letter_from(String name);

  /// Widget privacy mode: a letter arrived, sender hidden.
  ///
  /// In en, this message translates to:
  /// **'You got a letter'**
  String get widget_letter_hidden;

  /// Widget privacy mode: stands in for every nickname.
  ///
  /// In en, this message translates to:
  /// **'Buddy'**
  String get widget_name_hidden;

  /// Widget: room title and how many people are in it, the user included.
  ///
  /// In en, this message translates to:
  /// **'{title} · {count}'**
  String widget_room_count(String title, int count);

  /// Widget, two rooms: online members and everyone in the room, the user included.
  ///
  /// In en, this message translates to:
  /// **'{online} online · {count} total'**
  String widget_room_summary(int online, int count);

  /// Widget, two rooms: nobody else is online.
  ///
  /// In en, this message translates to:
  /// **'All asleep · {count} total'**
  String widget_room_all_asleep(int count);

  /// Widget, two rooms: the user is alone in this room.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a buddy'**
  String get widget_room_alone;

  /// Widget, two rooms: no letter in this room.
  ///
  /// In en, this message translates to:
  /// **'No letters yet'**
  String get widget_no_letter;

  /// Widget: nobody is signed in.
  ///
  /// In en, this message translates to:
  /// **'Open PetBridge to sign in'**
  String get widget_signed_out;

  /// Settings switch: hide nicknames on the home screen widget.
  ///
  /// In en, this message translates to:
  /// **'Widget privacy mode'**
  String get settings_widget_privacy;

  /// Subtitle of the widget privacy switch.
  ///
  /// In en, this message translates to:
  /// **'Hide nicknames on the home screen widget'**
  String get settings_widget_privacy_desc;

  /// Force update screen title (F6)
  ///
  /// In en, this message translates to:
  /// **'A new version is here'**
  String get update_title;

  /// Force update screen body
  ///
  /// In en, this message translates to:
  /// **'This version can no longer be used. Update to get back to your cabin.'**
  String get update_body;

  /// Force update screen button: opens the Play Store
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update_button;

  /// Shown in place of a part of the screen that failed to build (release builds)
  ///
  /// In en, this message translates to:
  /// **'Something went wrong here'**
  String get error_fallback_title;

  /// Error fallback button: back to the home tab
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get error_fallback_home;

  /// Settings switch: send anonymous usage events (on by default)
  ///
  /// In en, this message translates to:
  /// **'Share usage data'**
  String get settings_analytics;

  /// Settings switch subtitle under settings_analytics
  ///
  /// In en, this message translates to:
  /// **'Helps us improve PetBridge. Never includes your chats.'**
  String get settings_analytics_desc;

  /// RATE_LIMITED on a reply with reason reply_daily.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached today\'s replies in this room. Try again tomorrow'**
  String get chat_reply_daily;

  /// Button under a notice that opens the reply box.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get chat_reply_action;

  /// Hint of the reply box under a notice.
  ///
  /// In en, this message translates to:
  /// **'Reply to the poster…'**
  String get chat_reply_hint;

  /// Link under a notice with more than two replies.
  ///
  /// In en, this message translates to:
  /// **'View all {count} replies'**
  String chat_reply_view_all(int count);

  /// Title of the page with all replies to one notice.
  ///
  /// In en, this message translates to:
  /// **'Replies'**
  String get chat_replies_title;

  /// Shown when an inbox item or link points to a notice that was removed.
  ///
  /// In en, this message translates to:
  /// **'This notice is no longer available'**
  String get chat_notice_gone;

  /// Tooltip of the add-emoji button under a notice.
  ///
  /// In en, this message translates to:
  /// **'Add a reaction'**
  String get chat_reaction_add;

  /// Title of the inbox page and tooltip of the bell.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get inbox_title;

  /// Inbox action that marks every item read.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get inbox_read_all;

  /// Empty inbox.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get inbox_empty;

  /// Inbox item: a new room notice.
  ///
  /// In en, this message translates to:
  /// **'{name} posted a notice'**
  String inbox_notice_new(String name);

  /// Inbox item: a reply to the user's notice.
  ///
  /// In en, this message translates to:
  /// **'{name} replied to your notice'**
  String inbox_notice_reply(String name);

  /// Inbox item: one person reacted to the user's notice.
  ///
  /// In en, this message translates to:
  /// **'{name} reacted to your notice'**
  String inbox_notice_reaction(String name);

  /// Inbox item: several people reacted; count is everyone, others is count - 1.
  ///
  /// In en, this message translates to:
  /// **'{name} and {others} others reacted to your notice'**
  String inbox_notice_reaction_many(String name, int count, int others);

  /// Inbox item: someone joined.
  ///
  /// In en, this message translates to:
  /// **'{name} joined the cabin 🏠'**
  String inbox_member_joined(String name);

  /// Inbox item: the user was removed.
  ///
  /// In en, this message translates to:
  /// **'You\'ve left the cabin'**
  String get inbox_kicked;

  /// Inbox item: the room was dissolved.
  ///
  /// In en, this message translates to:
  /// **'The cabin was closed'**
  String get inbox_dissolved;

  /// Inbox item: the user's invite code stopped working.
  ///
  /// In en, this message translates to:
  /// **'The cabin is full, so your invite code no longer works'**
  String get inbox_code_void;

  /// Inbox item: a roommate checked in.
  ///
  /// In en, this message translates to:
  /// **'{name} checked in ✨'**
  String inbox_checkin_nudge(String name);

  /// Inbox item: a roommate asked to delete their account.
  ///
  /// In en, this message translates to:
  /// **'{name} asked to delete their account and will leave in 3 days'**
  String inbox_member_leaving(String name);

  /// Inbox item: a roommate withdrew their deletion.
  ///
  /// In en, this message translates to:
  /// **'{name} is back in the cabin 🏠'**
  String inbox_member_returned(String name);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'ko', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hans':
            return AppLocalizationsZhHans();
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
