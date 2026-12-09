import 'dart:async';

import 'package:mocktail/mocktail.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/storage/prefs_store.dart';
import 'package:petbridge/core/storage/secure_store.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/auth/data/auth_repository.dart';
import 'package:petbridge/features/auth/data/google_auth.dart';
import 'package:petbridge/features/invite/data/invite_repository.dart';
import 'package:petbridge/features/invite/data/poster_sink.dart';
import 'package:petbridge/features/onboarding/data/onboarding_repository.dart';
import 'package:petbridge/features/room/data/room_repository.dart';
import 'package:petbridge/features/safety/application/report_reason.dart';
import 'package:petbridge/features/safety/data/safety_repository.dart';

class MockAuthRepository extends Mock implements AuthRepository;

class MockGoogleAuth extends Mock implements GoogleAuth;

class MockPrefsStore extends Mock implements PrefsStore;

class MockOnboardingRepository extends Mock implements OnboardingRepository;

class MockRoomRepository extends Mock implements RoomRepository;

class MockInviteRepository extends Mock implements InviteRepository;

class MockPosterSink extends Mock implements PosterSink;

/// A [SessionController] that starts in [initial] and never touches the
/// network. Login calls throw [loginError] when set.
class FakeSessionController extends SessionController {
  new(this.initial);

  final Session initial;
  AppFailure? loginError;
  final List<String> calls = [];

  @override
  Session build() => initial;

  /// The current session; setting it moves the session on, as a login or
  /// user switch would.
  Session get next => state;
  set next(Session s) => state = s;

  @override
  Future<void> get restored => Future.value();

  @override
  Future<void> loginDev(String email) => _login('dev:$email');

  @override
  Future<void> loginGoogle() => _login('google');

  @override
  Future<void> loginApple() => _login('apple');

  Future<void> _login(String call) async {
    calls.add(call);
    final e = loginError;
    if (e != null) throw e;
  }

  @override
  Future<void> refreshMe() async {
    calls.add('refreshMe');
    final e = refreshError;
    refreshError = null;
    if (e != null) throw e;
  }

  /// Thrown once by the next [refreshMe] when set.
  AppFailure? refreshError;

  @override
  Future<void> logout() async {
    calls.add('logout');
    state = const SessionUnauthenticated();
  }

  /// Thrown by [changeNativeLang] when set.
  AppFailure? nativeLangError;

  @override
  Future<void> changeNativeLang(String tag) async {
    calls.add('changeNativeLang:$tag');
    final e = nativeLangError;
    if (e != null) throw e;
    if (state case SessionReady(:final me)) {
      state = SessionReady(
        Me(
          id: me.id,
          onboarded: me.onboarded,
          nickname: me.nickname,
          mbti: me.mbti,
          petType: me.petType,
          nativeLang: tag,
          ageBand: me.ageBand,
          tz: me.tz,
          nativeLangNextChangeAt: DateTime.utc(2099),
        ),
      );
    }
  }

  /// Thrown by [restore] and [deleteAccount] when set.
  AppFailure? accountError;

  @override
  Future<void> restore() async {
    calls.add('restore');
    final e = accountError;
    if (e != null) throw e;
  }

  /// Holds [deleteAccount] open until completed, when set.
  Completer<void>? deleteGate;

  @override
  Future<void> deleteAccount() async {
    calls.add('deleteAccount');
    await deleteGate?.future;
    final e = accountError;
    if (e != null) throw e;
    state = const SessionUnauthenticated(
      notice: SignOutNotice.deletionRequested,
    );
  }

  /// Lets tests move the session like the real controller would.
  Session get current => state;
  set current(Session s) => state = s;
}

/// In-memory [SecureStore].
class MemorySecureStore implements SecureStore {
  new([this.tokens]);

  TokenPair? tokens;
  int clearCount = 0;

  @override
  Future<TokenPair?> read() async => tokens;

  @override
  Future<void> write(TokenPair t) async => tokens = t;

  @override
  Future<void> clear() async {
    clearCount++;
    tokens = null;
  }
}

/// A [MockPrefsStore] that remembers the UI locale and succeeds otherwise.
MockPrefsStore stubPrefs([String? uiLocale]) {
  final prefs = MockPrefsStore();
  var stored = uiLocale;
  when(prefs.uiLocale).thenAnswer((_) async => stored);
  when(() => prefs.setUiLocale(any())).thenAnswer((inv) async {
    stored = inv.positionalArguments.first as String;
  });
  when(prefs.clear).thenAnswer((_) async => stored = null);
  var pushOn = true;
  var promptShown = false;
  when(prefs.pushEnabled).thenAnswer((_) async => pushOn);
  when(() => prefs.setPushEnabled(any())).thenAnswer((inv) async {
    pushOn = inv.positionalArguments.first as bool;
  });
  when(prefs.pushPromptShown).thenAnswer((_) async => promptShown);
  when(prefs.setPushPromptShown).thenAnswer((_) async => promptShown = true);
  var widgetPrivacy = false;
  when(prefs.widgetPrivacy).thenAnswer((_) async => widgetPrivacy);
  when(() => prefs.setWidgetPrivacy(any())).thenAnswer((inv) async {
    widgetPrivacy = inv.positionalArguments.first as bool;
  });
  var analyticsOn = true;
  when(prefs.analyticsEnabled).thenAnswer((_) async => analyticsOn);
  when(() => prefs.setAnalyticsEnabled(any())).thenAnswer((inv) async {
    analyticsOn = inv.positionalArguments.first as bool;
  });
  bool? widgetSeen;
  when(prefs.widgetInstalledSeen).thenAnswer((_) async => widgetSeen);
  when(() => prefs.setWidgetInstalledSeen(any())).thenAnswer((inv) async {
    widgetSeen = inv.positionalArguments.first as bool;
  });
  when(prefs.installId).thenAnswer((_) async => 'install-test');
  when(() => prefs.setInstallId(any())).thenAnswer((_) async {});
  return prefs;
}

/// In-memory [SafetyRepository] that records every call.
class FakeSafetyRepository implements SafetyRepository {
  final List<BlockedPerson> blocked = [];
  final List<String> calls = [];
  final List<
    ({
      String targetUserId,
      String roomId,
      String? messageId,
      ReportReason reason,
      String? note,
    })
  >
  reports = [];

  /// Thrown by the next [block] / [report] call when set.
  AppFailure? blockError;
  AppFailure? reportError;

  @override
  Future<List<BlockedPerson>> listBlocks() async => List.of(blocked);

  @override
  Future<void> block(String userId) async {
    calls.add('block:$userId');
    final e = blockError;
    if (e != null) throw e;
  }

  @override
  Future<void> unblock(String userId) async {
    calls.add('unblock:$userId');
  }

  @override
  Future<void> report({
    required String targetUserId,
    required String roomId,
    required ReportReason reason,
    String? messageId,
    String? note,
  }) async {
    calls.add('report:$targetUserId');
    final e = reportError;
    if (e != null) throw e;
    reports.add((
      targetUserId: targetUserId,
      roomId: roomId,
      messageId: messageId,
      reason: reason,
      note: note,
    ));
  }
}
