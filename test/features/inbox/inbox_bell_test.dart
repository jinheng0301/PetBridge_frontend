import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/features/inbox/application/inbox.dart';
import 'package:petbridge/features/inbox/presentation/inbox_bell.dart';

import '../../helpers/pump_app.dart';

class _Unread extends InboxUnread {
  new(this.value);

  final bool value;

  @override
  bool build() => value;
}

void main() {
  for (final unread in [true, false]) {
    testWidgets('bell shows its dot only when unread is $unread', (
      tester,
    ) async {
      await pumpLocalized(
        tester,
        const Scaffold(body: InboxBell()),
        overrides: [inboxUnreadProvider.overrideWith(() => _Unread(unread))],
      );
      expect(find.byTooltip(en.inbox_title), findsOneWidget);
      expect(
        find.byKey(const ValueKey('inbox-bell-dot')),
        unread ? findsOneWidget : findsNothing,
      );
    });
  }
}
