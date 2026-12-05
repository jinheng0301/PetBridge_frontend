import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/features/onboarding/application/ui_locale.dart';
import 'package:petbridge/features/push/application/push_startup.dart';
import 'package:petbridge/features/push/data/push_platform.dart';

import 'fake_push_platform.dart';

class _Ja extends UiLocale {
  @override
  Locale build() => const Locale('ja');
}

void main() {
  test('creates_the_channel_in_the_ui_language', () async {
    final platform = FakePushPlatform();
    final container = ProviderContainer(
      overrides: [
        pushPlatformProvider.overrideWithValue(platform),
        uiLocaleProvider.overrideWith(_Ja.new),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pushStartupProvider.future);
    expect(platform.channelNames, ['メッセージ']);
  });
}
