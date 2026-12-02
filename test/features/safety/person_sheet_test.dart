import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/features/safety/presentation/person_sheet.dart';

import '../../helpers/pump_app.dart';

void main() {
  late List<PersonAction?> results;

  setUp(() => results = []);

  Future<void> open(
    WidgetTester tester, {
    bool blocked = false,
    bool forMessage = false,
  }) async {
    await pumpLocalized(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => results.add(
            await showPersonSheet(
              context,
              title: 'Bo',
              blocked: blocked,
              forMessage: forMessage,
            ),
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('not blocked: report and block', (tester) async {
    await open(tester);
    expect(find.text('Bo'), findsOneWidget);
    expect(find.text(en.safety_report), findsOneWidget);
    expect(find.text(en.safety_block), findsOneWidget);
    expect(find.text(en.safety_unblock), findsNothing);
    expect(find.text(en.manage_remove), findsNothing);
  });

  testWidgets('blocked: unblock instead of block', (tester) async {
    await open(tester, blocked: true);
    expect(find.text(en.safety_unblock), findsOneWidget);
    expect(find.text(en.safety_block), findsNothing);
  });

  testWidgets('for a message the first row reports the message', (
    tester,
  ) async {
    await open(tester, forMessage: true);
    expect(find.text(en.safety_report), findsNothing);
    await tester.tap(find.text(en.safety_report_message));
    await tester.pumpAndSettle();
    expect(results, [PersonAction.report]);
  });
}
