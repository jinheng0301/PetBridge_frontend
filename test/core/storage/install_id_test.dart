import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/core/storage/install_id.dart';
import 'package:petbridge/core/storage/prefs_store.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('generates_once_and_reuses', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final first = await container.read(installIdProvider.future);
    expect(first, hasLength(32));

    final again = ProviderContainer();
    addTearDown(again.dispose);
    expect(await again.read(installIdProvider.future), first);
  });

  test('survives_prefs_clear', () async {
    final prefs = PrefsStore();
    await prefs.setInstallId('abc');
    await prefs.setPushPromptShown();
    await prefs.setPushEnabled(false);
    await prefs.clear();
    expect(await prefs.installId(), 'abc');
    expect(await prefs.pushPromptShown(), isTrue);
    expect(await prefs.pushEnabled(), isFalse);
  });

  test('push_enabled_defaults_true', () async {
    final prefs = PrefsStore();
    expect(await prefs.pushEnabled(), isTrue);
    expect(await prefs.pushPromptShown(), isFalse);
  });
}
