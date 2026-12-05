import 'package:petbridge/core/network/app_failure.dart';

/// Whether the account is in use or waiting out its deletion grace
/// period. (The generated client's `AccountState` is the wire form.)
enum AccountStatus { active, pendingDeletion }

/// The signed-in user as the app sees it (from `GET /me`).
class Me {
  const new({
    required this.id,
    required this.onboarded,
    this.nickname,
    this.mbti,
    this.petType,
    this.nativeLang,
    this.ageBand,
    this.tz,
    this.accountStatus = AccountStatus.active,
    this.deleteAfter,
    this.nativeLangNextChangeAt,
  });

  final String id;
  final bool onboarded;
  final String? nickname;
  final String? mbti;
  final String? petType;

  /// BCP-47 tag, e.g. `zh-Hant`.
  final String? nativeLang;

  /// `13_17` or `18_plus`.
  final String? ageBand;

  /// IANA time zone, e.g. `Asia/Tokyo`.
  final String? tz;

  final AccountStatus accountStatus;

  /// When a pending deletion becomes final; set only while pending.
  final DateTime? deleteAfter;

  /// When the native language may change again (UTC); `null` when it may
  /// change now.
  final DateTime? nativeLangNextChangeAt;
}

/// Where the user is in the app's lifecycle. The router only reads this.
sealed class Session {
  const new();
}

/// Starting up: reading tokens and loading `/me`. [failure] is set when
/// that could not finish (e.g. no network) and the user may retry.
final class SessionUnknown extends Session {
  const new({this.failure});

  final AppFailure? failure;
}

/// Why the user landed on the login page, when it is worth telling them.
enum SignOutNotice {
  /// Realtime close 4403: banned or erased.
  accountGone,

  /// Another device (or the operator) asked for this account's deletion.
  pendingDeletion,

  /// This device just asked for the deletion.
  deletionRequested,

  /// The grace period was over when the user tried to come back.
  accountErased,
}

final class SessionUnauthenticated extends Session {
  const new({this.notice});

  /// Shown once on the login page; `null` for an ordinary sign-out.
  final SignOutNotice? notice;
}

final class SessionNeedsOnboarding extends Session {
  const new(this.me);

  final Me me;
}

final class SessionReady extends Session {
  const new(this.me);

  final Me me;
}

/// Signed in again during the deletion grace period: only the come-back
/// page is reachable, and nothing connects to rooms or chat.
final class SessionPendingDeletion extends Session {
  const new(this.me, this.deleteAfter);

  final Me me;
  final DateTime deleteAfter;
}
