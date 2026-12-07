import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:petbridge/core/storage/install_id.dart';
import 'package:petbridge/core/storage/prefs_store.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/onboarding/application/ui_locale.dart';
import 'package:petbridge/features/push/application/device_registrar.dart';
import 'package:petbridge/features/push/data/device_repository.dart';
import 'package:petbridge/features/push/data/push_platform.dart';

import '../../helpers/fakes.dart';
import 'device_registrar_test.dart' show FakeDeviceRepository;
import 'fake_push_platform.dart';

const _alice = Me(id: 'alice', onboarded: true, nativeLang: 'ja');
const _bob = Me(id: 'bob', onboarded: true, nativeLang: 'ja');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeDeviceRepository repo;
  late FakePushPlatform platform;
  late FakeSessionController session;
  late MockPrefsStore prefs;
  late bool widgetOn;

  setUp(() {
    repo = FakeDeviceRepository();
    platform = FakePushPlatform();
    session = FakeSessionController(const SessionReady(_alice));
    prefs = stubPrefs('ja');
    widgetOn = false;
    when(prefs.pushEnabled).thenAnswer((_) async => true);
  });

  ProviderContainer make() {
    return ProviderContainer(
      overrides: [
        deviceRepositoryProvider.overrideWithValue(repo),
        pushPlatformProvider.overrideWithValue(platform),
        sessionControllerProvider.overrideWith(() => session),
        prefsStoreProvider.overrideWithValue(prefs),
        installIdProvider.overrideWith((ref) async => 'install-1'),
        widgetInstalledProvider.overrideWithValue(() async => widgetOn),
      ],
    )..listen(deviceRegistrarProvider, (_, _) {});
  }

  void settle(FakeAsync async) {
    async
      ..flushMicrotasks()
      ..elapse(const Duration(seconds: 1))
      ..flushMicrotasks();
  }

  test('registers_once_on_start', () {
    fakeAsync((async) {
      final c = make();
      settle(async);
      expect(repo.sent, hasLength(1));
      expect(repo.sent.single.locale, 'ja');
      c.dispose();
    });
  });

  test('onboarding_user_registers_too', () {
    fakeAsync((async) {
      session = FakeSessionController(const SessionNeedsOnboarding(_alice));
      final c = make();
      settle(async);
      expect(repo.sent, hasLength(1));
      c.dispose();
    });
  });

  test('signed_out_registers_nothing', () {
    fakeAsync((async) {
      session = FakeSessionController(const SessionUnauthenticated());
      final c = make();
      settle(async);
      expect(repo.sent, isEmpty);
      c.dispose();
    });
  });

  test('token_refresh_reregisters', () {
    fakeAsync((async) {
      final c = make();
      settle(async);
      platform.refreshToken('tok-2');
      settle(async);
      expect(repo.sent.map((b) => b.pushToken), ['tok-1', 'tok-2']);
      c.dispose();
    });
  });

  test('locale_change_reregisters', () {
    fakeAsync((async) {
      final c = make();
      settle(async);
      unawaited(c.read(uiLocaleProvider.notifier).set('ko'));
      settle(async);
      expect(repo.sent.map((b) => b.locale), ['ja', 'ko']);
      c.dispose();
    });
  });

  test('new_user_resets_last_sent', () {
    fakeAsync((async) {
      final c = make();
      settle(async);
      session.next = const SessionReady(_bob);
      settle(async);
      expect(repo.sent, hasLength(2));
      c.dispose();
    });
  });

  test('widget_added_then_resume_reregisters', () {
    fakeAsync((async) {
      final c = make();
      settle(async);
      widgetOn = true;
      [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ].forEach(
        TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged,
      );
      settle(async);
      expect(repo.sent.map((b) => b.widgetInstalled), [false, true]);
      c.dispose();
    });
  });

  test('resume_reregisters_after_a_change_outside_the_app', () {
    fakeAsync((async) {
      final binding = TestWidgetsFlutterBinding.instance;
      final c = make();
      settle(async);
      expect(repo.sent.single.pushToken, 'tok-1');
      platform.current = PushPermission.denied;
      [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ].forEach(binding.handleAppLifecycleStateChanged);
      settle(async);
      expect(repo.sent.map((b) => b.pushToken), ['tok-1', '']);
      c.dispose();
    });
  });

  test('resume_retries_a_failed_registration', () {
    fakeAsync((async) {
      final binding = TestWidgetsFlutterBinding.instance;
      repo.fail = true;
      final c = make();
      settle(async);
      expect(repo.sent, isEmpty);
      repo.fail = false;
      [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ].forEach(binding.handleAppLifecycleStateChanged);
      settle(async);
      expect(repo.sent, hasLength(1));
      c.dispose();
    });
  });
}
