import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/core/network/app_failure.dart';

/// Where crashes and unexpected request failures go (Crashlytics, F6 spec
/// 6.3). Never given message text, nicknames, codes or emails: only the
/// backend's opaque user id and a failure's code, status and request id.
abstract interface class CrashReporter {
  /// The signed-in user's backend id; `null` clears it (signed out).
  Future<void> setUser(String? id);

  /// A request that failed in a way the app does not expect (see
  /// `CrashReportInterceptor`), as a non-fatal.
  Future<void> recordFailure(AppFailure f);
}

/// Until bootstrap installs Crashlytics, and in tests.
class NoopCrashReporter implements CrashReporter {
  const new();

  @override
  Future<void> setUser(String? id) async {}

  @override
  Future<void> recordFailure(AppFailure f) async {}
}

class FirebaseCrashReporter implements CrashReporter {
  new([FirebaseCrashlytics? crashlytics])
    : _c = crashlytics ?? FirebaseCrashlytics.instance;

  final FirebaseCrashlytics _c;

  @override
  Future<void> setUser(String? id) => _c.setUserIdentifier(id ?? '');

  @override
  Future<void> recordFailure(AppFailure f) async {
    await _c.setCustomKey('request_id', f.requestId ?? '');
    await _c.setCustomKey('code', f.code);
    await _c.setCustomKey('status', f.status ?? 0);
    await _c.recordError(f, StackTrace.current, reason: 'request failed');
  }
}

/// Bootstrap overrides it with [FirebaseCrashReporter].
final crashReporterProvider = Provider<CrashReporter>(
  (_) => const NoopCrashReporter(),
);
