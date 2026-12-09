import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/analytics/analytics.dart';
import 'package:petbridge/features/chat/presentation/widgets/polish_toggle.dart';

import '../../helpers/fake_analytics.dart';
import '../../helpers/pump_app.dart';

void main() {
  testWidgets('switching logs polish_toggled with the new value', (
    tester,
  ) async {
    final analytics = FakeAnalytics();
    final changes = <bool>[];
    await pumpLocalized(
      tester,
      Scaffold(
        body: PolishToggle(value: false, enabled: true, onChanged: changes.add),
      ),
      overrides: [analyticsProvider.overrideWithValue(analytics)],
    );

    await tester.tap(find.text(en.chat_polish_toggle));
    await tester.pump();

    expect(changes, [true]);
    expect(analytics.events, [AnalyticsEvent.polishToggled(on: true)]);
  });
}
