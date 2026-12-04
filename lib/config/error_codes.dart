import 'package:intl/intl.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';

/// The ARB key for a server error code.
String errorL10nKey(String code) => 'err_$code';

/// The user-facing text for [f]. Unknown codes fall back to `err_UNKNOWN`;
/// the server's `message` is never shown.
String localizedError(AppLocalizations l, AppFailure f) => switch (f.code) {
  'NETWORK' => l.err_NETWORK,
  'NOT_READY' => l.err_NOT_READY,
  'VALIDATION_FAILED' => l.err_VALIDATION_FAILED,
  'PROVIDER_NOT_CONFIGURED' => l.err_PROVIDER_NOT_CONFIGURED,
  'ACCOUNT_DISABLED' => l.err_ACCOUNT_DISABLED,
  'RATE_LIMITED' => l.err_RATE_LIMITED,
  'APPLE_LOGIN_UNAVAILABLE' => l.err_APPLE_LOGIN_UNAVAILABLE,
  'GOOGLE_SIGN_IN_FAILED' => l.err_GOOGLE_SIGN_IN_FAILED,
  'CODE_INVALID' => l.err_CODE_INVALID,
  'ROOM_FULL' => l.err_ROOM_FULL,
  'ALREADY_MEMBER' => l.err_ALREADY_MEMBER,
  'AGE_RESTRICTED' => l.err_AGE_RESTRICTED,
  'ROOM_LIMIT' => l.err_ROOM_LIMIT,
  'CODE_COOLDOWN' => l.err_CODE_COOLDOWN,
  'ONBOARDING_REQUIRED' => l.err_ONBOARDING_REQUIRED,
  'CODE_ISSUE_LIMIT' => l.err_CODE_ISSUE_LIMIT,
  'NOT_ROOM_OWNER' => l.err_NOT_ROOM_OWNER,
  'OWNER_CANNOT_LEAVE' => l.err_OWNER_CANNOT_LEAVE,
  'ROOM_NOT_FOUND' => l.err_ROOM_NOT_FOUND,
  'CODE_NOT_FOUND' => l.share_card_expired,
  'BLOCK_LIMIT' => l.err_BLOCK_LIMIT,
  'CONTENT_BLOCKED' => _contentBlocked(l, f),
  'NATIVE_LANG_COOLDOWN' => _nativeLangCooldown(l, f),
  'QUOTA_EXCEEDED' => switch (f.details['reason']) {
    'daily_quota' => l.err_QUOTA_daily,
    'minute_limit' => l.err_QUOTA_minute,
    _ => l.err_QUOTA_unavailable,
  },
  _ => l.err_UNKNOWN,
};

/// Names the day `details.next_change_at` falls on, in local time.
String _nativeLangCooldown(AppLocalizations l, AppFailure f) {
  final raw = f.details['next_change_at'];
  final at = raw is String ? DateTime.tryParse(raw) : null;
  return at == null
      ? l.err_NATIVE_LANG_COOLDOWN_soon
      : l.err_NATIVE_LANG_COOLDOWN(formatDay(l, at));
}

/// [at] as a local date in the UI language, e.g. `Jan 3, 2027`.
String formatDay(AppLocalizations l, DateTime at) {
  final tag = l.localeName;
  return DateFormat.yMMMd(
    DateFormat.localeExists(tag) ? tag : tag.split('_').first,
  ).format(at.toLocal());
}

/// Without `fields` a message was refused; onboarding names `nickname`.
String _contentBlocked(AppLocalizations l, AppFailure f) {
  if (!f.details.containsKey('fields')) return l.chat_undelivered;
  final fields = f.details['fields'];
  return fields is List && fields.contains('nickname')
      ? l.onb_nickname_err_server
      : l.err_UNKNOWN;
}
