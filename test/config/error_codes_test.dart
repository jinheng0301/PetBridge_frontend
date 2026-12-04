import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:petbridge/config/error_codes.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/core/network/app_failure.dart';

void main() {
  final l = lookupAppLocalizations(const Locale('en'));

  // The app gets date symbols from the Material localizations delegate.
  setUpAll(() => initializeDateFormatting('en'));

  test('error key is err_<CODE>', () {
    expect(errorL10nKey('ROOM_LIMIT'), 'err_ROOM_LIMIT');
  });

  test('known code uses its own text', () {
    expect(localizedError(l, const AppFailure('NETWORK')), l.err_NETWORK);
    expect(
      localizedError(l, const AppFailure('NOT_READY', status: 503)),
      l.err_NOT_READY,
    );
  });

  test('unknown code falls back to err_UNKNOWN', () {
    expect(localizedError(l, const AppFailure('SOMETHING_NEW')), l.err_UNKNOWN);
  });

  test('join and code errors have their own text', () {
    for (final code in const [
      'CODE_INVALID',
      'ROOM_FULL',
      'ALREADY_MEMBER',
      'AGE_RESTRICTED',
      'ROOM_LIMIT',
      'CODE_COOLDOWN',
      'ONBOARDING_REQUIRED',
      'CODE_ISSUE_LIMIT',
    ]) {
      expect(
        localizedError(l, AppFailure(code)),
        isNot(l.err_UNKNOWN),
        reason: code,
      );
    }
  });

  test('room admin errors have their own text', () {
    for (final code in const [
      'NOT_ROOM_OWNER',
      'OWNER_CANNOT_LEAVE',
      'ROOM_NOT_FOUND',
    ]) {
      expect(
        localizedError(l, AppFailure(code)),
        isNot(l.err_UNKNOWN),
        reason: code,
      );
    }
  });

  test('QUOTA_EXCEEDED is told apart by its reason', () {
    AppFailure quota(Object? reason) =>
        AppFailure('QUOTA_EXCEEDED', status: 429, details: {'reason': ?reason});

    expect(localizedError(l, quota('daily_quota')), l.err_QUOTA_daily);
    expect(localizedError(l, quota('minute_limit')), l.err_QUOTA_minute);
    expect(localizedError(l, quota('global_budget')), l.err_QUOTA_unavailable);
    expect(localizedError(l, quota('disabled')), l.err_QUOTA_unavailable);
    expect(localizedError(l, quota('brand_new')), l.err_QUOTA_unavailable);
    expect(localizedError(l, quota(null)), l.err_QUOTA_unavailable);
    expect({
      l.err_QUOTA_daily,
      l.err_QUOTA_minute,
      l.err_QUOTA_unavailable,
    }, hasLength(3));
  });

  test('CONTENT_BLOCKED on a message says it was not delivered', () {
    expect(
      localizedError(l, const AppFailure('CONTENT_BLOCKED', status: 422)),
      l.chat_undelivered,
    );
  });

  test('CONTENT_BLOCKED on a nickname asks for another one', () {
    expect(
      localizedError(
        l,
        const AppFailure(
          'CONTENT_BLOCKED',
          status: 422,
          details: {
            'fields': ['nickname'],
          },
        ),
      ),
      l.onb_nickname_err_server,
    );
  });

  test('CONTENT_BLOCKED on an unknown field falls back to err_UNKNOWN', () {
    expect(
      localizedError(
        l,
        const AppFailure(
          'CONTENT_BLOCKED',
          status: 422,
          details: {
            'fields': ['bio'],
          },
        ),
      ),
      l.err_UNKNOWN,
    );
  });

  test('polish conflicts fall back to err_UNKNOWN', () {
    for (final code in const ['POLISH_NOT_READY', 'DELIVERY_NOT_FOUND']) {
      expect(localizedError(l, AppFailure(code)), l.err_UNKNOWN, reason: code);
    }
  });
  test('F4b codes', () {
    expect(
      localizedError(l, const AppFailure('CODE_NOT_FOUND', status: 404)),
      l.share_card_expired,
    );
    expect(
      localizedError(l, const AppFailure('BLOCK_LIMIT', status: 409)),
      l.err_BLOCK_LIMIT,
    );
    expect(
      localizedError(
        l,
        const AppFailure('ACCOUNT_PENDING_DELETION', status: 403),
      ),
      l.err_UNKNOWN,
    );
  });

  test('native language cooldown names the date', () {
    final text = localizedError(
      l,
      const AppFailure(
        'NATIVE_LANG_COOLDOWN',
        details: {'next_change_at': '2027-01-03T06:48:55Z'},
      ),
    );
    expect(text, isNot(l.err_UNKNOWN));
    expect(text, contains('2027'));
    expect(text, contains('Jan'));
  });

  test('native language cooldown without a date still has its text', () {
    final text = localizedError(l, const AppFailure('NATIVE_LANG_COOLDOWN'));
    expect(text, isNot(l.err_UNKNOWN));
  });
}
