import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/storage/install_id.dart';
import 'package:petbridge/core/storage/prefs_store.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/push/application/device_registrar.dart';
import 'package:petbridge/features/push/application/push_status.dart';
import 'package:petbridge/features/push/data/device_repository.dart';
import 'package:petbridge/features/push/data/push_platform.dart';

import '../../helpers/fakes.dart';
import 'device_registrar_test.dart' show FakeDeviceRepository;
import 'fake_push_platform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakePushPlatform platform;
  late MockPrefsStore prefs;
  late FakeDeviceRepository repo;

  setUp(() {
    platform = FakePushPlatform();
    prefs = stubPrefs('en');
    repo = FakeDeviceRepository();
  });

  ProviderContainer make() => ProviderContainer(
    overrides: [
      pushPlatformProvider.overrideWithValue(platform),
      prefsStoreProvider.overrideWithValue(prefs),
      deviceRepositoryProvider.overrideWithValue(repo),
      installIdProvider.overrideWith((ref) async => 'install-1'),
      widgetInstalledProvider.overrideWithValue(() async => false),
      sessionControllerProvider.overrideWith(
        () => FakeSessionController(
          const SessionReady(Me(id: 'me', onboarded: true)),
        ),
      ),
    ],
  );

  Future<PushSwitch> read(ProviderContainer c) =>
      c.read(pushStatusProvider.future);

  test('enabled_and_granted_is_on', () async {
    final c = make();
    addTearDown(c.dispose);
    expect(await read(c), PushSwitch.on);
  });

  test('disabled_is_off', () async {
    await prefs.setPushEnabled(false);
    final c = make();
    addTearDown(c.dispose);
    expect(await read(c), PushSwitch.off);
  });

  test('enabled_without_permission_is_blocked_by_system', () async {
    platform.current = PushPermission.denied;
    final c = make();
    addTearDown(c.dispose);
    expect(await read(c), PushSwitch.blockedBySystem);
  });

  test('turning_off_stores_it', () async {
    final c = make();
    addTearDown(c.dispose);
    await read(c);
    await c.read(pushStatusProvider.notifier).setEnabled(false);
    expect(await prefs.pushEnabled(), isFalse);
    expect(c.read(pushStatusProvider).value, PushSwitch.off);
  });

  test('enable_when_denied_requests_permission', () async {
    await prefs.setPushEnabled(false);
    platform
      ..current = PushPermission.denied
      ..onRequest = PushPermission.granted;
    final c = make();
    addTearDown(c.dispose);
    await read(c);
    await c.read(pushStatusProvider.notifier).setEnabled(true);
    expect(platform.requests, 1);
    expect(platform.settingsOpened, 0);
    expect(c.read(pushStatusProvider).value, PushSwitch.on);
  });

  test('enable_when_permanently_denied_opens_settings', () async {
    await prefs.setPushEnabled(false);
    platform.current = PushPermission.permanentlyDenied;
    final c = make();
    addTearDown(c.dispose);
    await read(c);
    await c.read(pushStatusProvider.notifier).setEnabled(true);
    expect(platform.requests, 0);
    expect(platform.settingsOpened, 1);
    expect(c.read(pushStatusProvider).value, PushSwitch.blockedBySystem);
  });

  test('resume_after_revoke_reports_empty_token', () {
    fakeAsync((async) {
      final c = make()
        ..listen(deviceRegistrarProvider, (_, _) {})
        ..listen(pushStatusProvider, (_, _) {});
      async
        ..flushMicrotasks()
        ..elapse(const Duration(seconds: 1));
      expect(repo.sent.last.pushToken, 'tok-1');

      platform.current = PushPermission.denied;
      unawaited(c.read(pushStatusProvider.notifier).recheck());
      async
        ..flushMicrotasks()
        ..elapse(const Duration(seconds: 1));
      expect(c.read(pushStatusProvider).value, PushSwitch.blockedBySystem);
      expect(repo.sent.last.pushToken, '');
      c.dispose();
    });
  });
}
