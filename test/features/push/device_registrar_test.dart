import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/push/application/device_registrar.dart';
import 'package:petbridge/features/push/data/device_repository.dart';
import 'package:petbridge/features/push/data/push_platform.dart';
import 'package:petbridge/gen/exports.dart';

import 'fake_push_platform.dart';

class FakeDeviceRepository implements DeviceRepository {
  final List<DeviceRegistration> sent = [];
  bool fail = false;

  @override
  Future<void> register(DeviceRegistration body) async {
    if (fail) throw const AppFailure('INTERNAL', status: 500);
    sent.add(body);
  }
}

void main() {
  late FakeDeviceRepository repo;
  late FakePushPlatform platform;
  late bool enabled;
  late String locale;
  late Future<bool> Function() installed;

  setUp(() {
    installed = () async => false;
    repo = FakeDeviceRepository();
    platform = FakePushPlatform();
    enabled = true;
    locale = 'ja';
  });

  DeviceRegistrar make() => DeviceRegistrar(
    repository: repo,
    platform: platform,
    installId: () async => 'install-1',
    pushEnabled: () async => enabled,
    locale: () => locale,
    widgetInstalled: () => installed(),
  );

  test('registers_with_every_field', () {
    fakeAsync((async) {
      make().poke();
      async.elapse(const Duration(seconds: 1));
      expect(repo.sent, hasLength(1));
      final body = repo.sent.single;
      expect(body.installId, 'install-1');
      expect(body.platform, DeviceRegistrationPlatform.android);
      expect(body.pushToken, 'tok-1');
      expect(body.locale, 'ja');
      expect(body.widgetInstalled, isFalse);
    });
  });

  test('widget_installed_true_when_any', () {
    fakeAsync((async) {
      installed = () async => true;
      make().poke();
      async.elapse(const Duration(seconds: 1));
      expect(repo.sent.single.widgetInstalled, isTrue);
    });
  });

  test('a failing widget hook does not change the registration', () {
    fakeAsync((async) {
      installed = () async => true;
      DeviceRegistrar(
        repository: repo,
        platform: platform,
        installId: () async => 'install-1',
        pushEnabled: () async => enabled,
        locale: () => locale,
        widgetInstalled: () => installed(),
        onWidgetChecked: (_) async => throw StateError('prefs'),
      ).poke();
      async.elapse(const Duration(seconds: 1));
      expect(repo.sent.single.widgetInstalled, isTrue);
    });
  });

  test('widget_installed_error_is_false', () {
    fakeAsync((async) {
      installed = () async => throw StateError('no widget plugin');
      make().poke();
      async.elapse(const Duration(seconds: 1));
      expect(repo.sent.single.widgetInstalled, isFalse);
    });
  });

  test('widget_added_reregisters', () {
    fakeAsync((async) {
      final r = make()..poke();
      async.elapse(const Duration(seconds: 1));
      installed = () async => true;
      r.poke();
      async.elapse(const Duration(seconds: 1));
      expect(repo.sent.map((b) => b.widgetInstalled), [false, true]);
    });
  });

  test('debounces_bursts', () {
    fakeAsync((async) {
      final r = make();
      for (var i = 0; i < 5; i++) {
        r.poke();
        async.elapse(const Duration(milliseconds: 100));
      }
      async.elapse(const Duration(seconds: 1));
      expect(repo.sent, hasLength(1));
    });
  });

  test('skips_identical_body', () {
    fakeAsync((async) {
      final r = make()..poke();
      async.elapse(const Duration(seconds: 1));
      r.poke();
      async.elapse(const Duration(seconds: 1));
      expect(repo.sent, hasLength(1));
    });
  });

  test('disabled_sends_empty_token', () {
    fakeAsync((async) {
      enabled = false;
      make().poke();
      async.elapse(const Duration(seconds: 1));
      expect(repo.sent.single.pushToken, '');
    });
  });

  test('no_permission_sends_empty_token', () {
    fakeAsync((async) {
      platform.current = PushPermission.denied;
      make().poke();
      async.elapse(const Duration(seconds: 1));
      expect(repo.sent.single.pushToken, '');
    });
  });

  test('missing_token_sends_empty_token', () {
    fakeAsync((async) {
      platform.fcmToken = null;
      make().poke();
      async.elapse(const Duration(seconds: 1));
      expect(repo.sent.single.pushToken, '');
    });
  });

  test('changed_locale_reregisters', () {
    fakeAsync((async) {
      final r = make()..poke();
      async.elapse(const Duration(seconds: 1));
      locale = 'ko';
      r.poke();
      async.elapse(const Duration(seconds: 1));
      expect(repo.sent.map((b) => b.locale), ['ja', 'ko']);
    });
  });

  test('failure_is_silent_and_next_poke_retries', () {
    fakeAsync((async) {
      repo.fail = true;
      final r = make()..poke();
      async.elapse(const Duration(seconds: 1));
      expect(repo.sent, isEmpty);
      repo.fail = false;
      r.poke();
      async.elapse(const Duration(seconds: 1));
      expect(repo.sent, hasLength(1));
    });
  });

  test('dispose_cancels_pending', () {
    fakeAsync((async) {
      make()
        ..poke()
        ..dispose();
      async.elapse(const Duration(seconds: 1));
      expect(repo.sent, isEmpty);
    });
  });
}
