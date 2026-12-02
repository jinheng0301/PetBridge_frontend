import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';
import 'package:petbridge/features/safety/application/blocks.dart';
import 'package:petbridge/features/safety/data/safety_repository.dart';
import 'package:petbridge/features/settings/presentation/blocked_list_page.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';

class _FailingOnce extends FakeSafetyRepository {
  bool fail = true;

  @override
  Future<List<BlockedPerson>> listBlocks() async {
    if (fail) throw const AppFailure('NETWORK');
    return await super.listBlocks();
  }
}

void main() {
  late FakeSafetyRepository safety;

  setUp(() {
    safety = FakeSafetyRepository()
      ..blocked.addAll([
        BlockedPerson(
          userId: 'a',
          nickname: 'Yuki',
          petType: 'happy_shiba',
          blockedAt: DateTime.utc(2026, 12),
        ),
        BlockedPerson(userId: 'b', blockedAt: DateTime.utc(2026, 11)),
      ]);
  });

  Future<void> pump(WidgetTester tester) => pumpLocalized(
    tester,
    const BlockedListPage(),
    overrides: [
      safetyRepositoryProvider.overrideWithValue(safety),
      readyUserIdProvider.overrideWith((_) => 'me'),
      blockEffectsProvider.overrideWithValue((
        dropMessages: (_) async {},
        restoreHistory: (_) async {},
      )),
    ],
  );

  testWidgets('lists newest first; an erased account is a deleted user', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Yuki'), findsOneWidget);
    expect(find.text(en.chat_sender_deleted), findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(const Key('blocked-a'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('blocked-b'))).dy),
    );
  });

  testWidgets('unblock removes the row and offers undo', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('unblock-a')));
    await tester.pumpAndSettle();

    expect(safety.calls, ['unblock:a']);
    expect(find.byKey(const Key('blocked-a')), findsNothing);
    expect(find.text(en.safety_unblocked_toast), findsOneWidget);

    await tester.tap(find.text(en.safety_undo));
    await tester.pumpAndSettle();
    expect(safety.calls, ['unblock:a', 'block:a']);
    expect(find.byKey(const Key('blocked-a')), findsOneWidget);
  });

  testWidgets('an empty list says so', (tester) async {
    safety.blocked.clear();
    await pump(tester);
    expect(find.text(en.settings_blocked_empty), findsOneWidget);
  });

  testWidgets('a failed load offers retry', (tester) async {
    final failing = _FailingOnce();
    safety = failing;
    await pump(tester);
    expect(find.text(en.common_retry), findsOneWidget);

    failing.fail = false;
    await tester.tap(find.text(en.common_retry));
    await tester.pumpAndSettle();
    expect(find.text(en.settings_blocked_empty), findsOneWidget);
  });
}
