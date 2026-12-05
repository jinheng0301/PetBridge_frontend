import 'package:flutter_riverpod/misc.dart';
import 'package:petbridge/core/storage/install_id.dart';
import 'package:petbridge/core/storage/prefs_store.dart';
import 'package:petbridge/features/push/data/device_repository.dart';
import 'package:petbridge/features/push/data/push_platform.dart';

import '../features/push/device_registrar_test.dart' show FakeDeviceRepository;
import '../features/push/fake_push_platform.dart';
import 'fakes.dart';

/// Push wiring for screen tests: a fake platform (permission denied, so
/// the explainer would show), stubbed prefs and a device repository that
/// records registrations.
List<Override> pushOverrides({
  FakePushPlatform? platform,
  MockPrefsStore? prefs,
  FakeDeviceRepository? devices,
}) => [
  pushPlatformProvider.overrideWithValue(
    platform ??
        FakePushPlatform(
          current: PushPermission.denied,
          onRequest: PushPermission.granted,
        ),
  ),
  prefsStoreProvider.overrideWithValue(prefs ?? stubPrefs('en')),
  deviceRepositoryProvider.overrideWithValue(devices ?? FakeDeviceRepository()),
  installIdProvider.overrideWith((ref) async => 'install-test'),
];
