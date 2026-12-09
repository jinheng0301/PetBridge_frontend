import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/network/dio_client.dart';
import 'package:petbridge/core/network/token_refresher.dart';
import 'package:petbridge/core/storage/prefs_store.dart';
import 'package:petbridge/core/storage/secure_store.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/data/auth_repository.dart';
import 'package:petbridge/features/auth/data/google_auth.dart';

/// Owns the [Session]. Starts in [SessionUnknown] and restores from the
/// stored tokens; the login methods throw [AppFailure] for the UI to show.
class SessionController extends Notifier<Session> {
  static const appleUnavailable = 'APPLE_LOGIN_UNAVAILABLE';

  late Future<void> _restored;

  /// Completes when the startup restore (or the last [retry]) has finished.
  Future<void> get restored => _restored;

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  Session build() {
    _restored = _restore();
    return const SessionUnknown();
  }

  /// Runs the startup restore again after it failed (e.g. no network).
  Future<void> retry() {
    state = const SessionUnknown();
    return _restored = _restore();
  }

  Future<void> _restore() async {
    // Let build() return before the state is replaced.
    await Future<void>.value();
    final tokens = await ref.read(secureStoreProvider).read();
    if (tokens == null) {
      state = const SessionUnauthenticated();
      return;
    }
    try {
      await _loadMe();
    } on AppFailure catch (f) {
      if (_isTransient(f)) {
        state = SessionUnknown(failure: f);
      } else {
        await ref.read(secureStoreProvider).clear();
        state = const SessionUnauthenticated();
      }
    }
  }

  /// Failures worth a retry rather than a trip back to the login page.
  static bool _isTransient(AppFailure f) =>
      f.code == AppFailure.network ||
      f.code == AppFailure.unknown ||
      (f.status ?? 0) >= 500;

  Future<void> _loadMe() async => _enter(await _repo.me());

  /// How long a pending deletion lasts when the server gave no time.
  static const _gracePeriod = Duration(hours: 72);

  void _enter(Me me) {
    if (me.accountStatus == AccountStatus.pendingDeletion) {
      final after =
          me.deleteAfter ?? ref.read(clockProvider)().add(_gracePeriod);
      state = SessionPendingDeletion(me, after);
      return;
    }
    state = me.onboarded ? SessionReady(me) : SessionNeedsOnboarding(me);
  }

  /// True while [deleteAccount] runs: its own cleanup wins over the
  /// 403s and the 4403 close that the deletion itself causes.
  bool _deleting = false;

  /// How the user last signed in during this run (`google` / `dev`), for
  /// the `signup_complete` event; `null` after a restart.
  String? lastLoginMethod;

  Future<void> loginDev(String email) async {
    await _repo.loginDev(email);
    lastLoginMethod = 'dev';
    await _loadMe();
  }

  /// Does nothing when the user cancels the Google sheet.
  Future<void> loginGoogle() async {
    final idToken = await ref.read(googleAuthProvider).signIn();
    if (idToken == null) return;
    await _repo.loginGoogle(idToken);
    lastLoginMethod = 'google';
    await _loadMe();
  }

  /// Apple sign-in is deferred in phase 1 (Android only), so this always
  /// reports it as unavailable.
  Future<void> loginApple() async {
    throw const AppFailure(appleUnavailable);
  }

  /// Reloads `/me`, e.g. after onboarding completes. Throws [AppFailure].
  Future<void> refreshMe() => _loadMe();

  /// `PATCH /me` with a new native language; the session then holds the
  /// returned profile. Throws [AppFailure] and leaves the session as it was.
  /// The UI language is not touched (language detection spec 7.1).
  Future<void> changeNativeLang(String tag) async =>
      _enter(await _repo.updateNativeLang(tag));

  /// Ends the session: server logout (best effort), local tokens and
  /// preferences cleared, Google signed out. Then [onLogoutProvider] runs
  /// for the user who was signed in.
  Future<void> logout() async {
    // Read first: the session may expire while the server is being told.
    final userId = _userId;
    await _repo.logout();
    await _wipeLocal(userId);
  }

  /// `DELETE /me`, then the same local cleanup as [logout] without telling
  /// the server (it has already revoked every token). Throws [AppFailure]
  /// and keeps the session when the server refuses.
  Future<void> deleteAccount() async {
    // One at a time: a second tap must not send a second DELETE.
    if (_deleting) return;
    final userId = _userId;
    _deleting = true;
    try {
      await _repo.deleteMe();
      await ref.read(secureStoreProvider).clear();
      await _wipeLocal(userId, notice: SignOutNotice.deletionRequested);
    } finally {
      _deleting = false;
    }
  }

  /// `POST /me/restore` from the come-back page. Throws [AppFailure]; on
  /// `ACCOUNT_DISABLED` (too late, the account is gone) this device's data
  /// is wiped first.
  Future<void> restore() async {
    final userId = _userId;
    try {
      _enter(await _repo.restore());
    } on AppFailure catch (f) {
      if (f.code == 'ACCOUNT_DISABLED') {
        await ref.read(secureStoreProvider).clear();
        await _wipeLocal(userId, notice: SignOutNotice.accountErased);
      }
      rethrow;
    }
  }

  String? get _userId => switch (state) {
    SessionReady(:final me) ||
    SessionNeedsOnboarding(:final me) ||
    SessionPendingDeletion(:final me) => me.id,
    SessionUnknown() || SessionUnauthenticated() => null,
  };

  /// Google signed out, preferences cleared, signed out with [notice], then
  /// [onLogoutProvider] for [userId]. Tokens are the caller's job.
  Future<void> _wipeLocal(String? userId, {SignOutNotice? notice}) async {
    try {
      await ref.read(googleAuthProvider).signOut();
    } on Object {
      // Not signed in with Google, or the plugin failed; nothing to undo.
    }
    await ref.read(prefsStoreProvider).clear();
    state = SessionUnauthenticated(notice: notice);
    if (userId == null) return;
    try {
      await ref.read(onLogoutProvider)(userId);
    } on Object {
      // The session has ended either way.
    }
  }

  /// Called when the session ends without a logout; tokens are already
  /// cleared. Local data stays: the same user may sign in again. Ignored
  /// while [deleteAccount] runs, and once already signed out (a late 403
  /// must not replace the notice the user is about to see).
  void expire([SessionEnd reason = SessionEnd.expired]) {
    if (_deleting || state is SessionUnauthenticated) return;
    // Refused while waiting out a deletion: the grace period is over and
    // the account is gone, so nothing of it stays on this device.
    if (state case SessionPendingDeletion(:final me)) {
      unawaited(_wipeLocal(me.id, notice: SignOutNotice.accountErased));
      return;
    }
    state = SessionUnauthenticated(
      notice: switch (reason) {
        SessionEnd.expired => null,
        SessionEnd.accountGone => SignOutNotice.accountGone,
        SessionEnd.pendingDeletion => SignOutNotice.pendingDeletion,
      },
    );
  }
}

final sessionControllerProvider = NotifierProvider<SessionController, Session>(
  SessionController.new,
);

/// Deletes the local data of a user who logged out. The app root overrides
/// it, because auth does not know the features that hold such data.
final onLogoutProvider = Provider<Future<void> Function(String userId)>(
  (_) => (_) async {},
);

/// Connects the network layer to the auth feature. Pass to the root
/// `ProviderScope`.
final List<Override> authNetworkOverrides = [
  refreshFnProvider.overrideWith(
    (ref) =>
        (rt) => ref.read(authRepositoryProvider).refresh(rt),
  ),
  onSessionExpiredProvider.overrideWith(
    (ref) =>
        (reason) => ref.read(sessionControllerProvider.notifier).expire(reason),
  ),
];
