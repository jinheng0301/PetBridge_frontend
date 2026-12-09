import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/app/analytics_user_props.dart';
import 'package:petbridge/core/analytics/analytics.dart';
import 'package:petbridge/core/storage/prefs_store.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';

import '../helpers/fake_analytics.dart';
import '../helpers/fakes.dart';

void main() {
  test(
    'sets ui_lang and native_lang, and clears native_lang signed out',
    () async {
      final analytics = FakeAnalytics();
      final session = FakeSessionController(
        const SessionReady(
          Me(id: 'me', onboarded: true, nickname: 'Aki', nativeLang: 'ja'),
        ),
      );
      final c = ProviderContainer(
        overrides: [
          analyticsProvider.overrideWithValue(analytics),
          sessionControllerProvider.overrideWith(() => session),
          prefsStoreProvider.overrideWithValue(stubPrefs('en')),
        ],
      );
      addTearDown(c.dispose);

      c.listen(analyticsUserPropsProvider, (_, _) {});
      await pumpEventQueue();
      c.read(analyticsUserPropsProvider);
      expect(analytics.sink.userProperties['native_lang'], 'ja');
      expect(analytics.sink.userProperties['ui_lang'], isNotNull);

      session.next = const SessionUnauthenticated();
      c.read(analyticsUserPropsProvider);
      await pumpEventQueue();

      expect(analytics.sink.userProperties['native_lang'], isNull);
      expect(analytics.sink.userProperties.containsKey('user_id'), isFalse);
    },
  );
}
