import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/auth/application/session.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/chat/application/reactions.dart';
import 'package:petbridge/features/chat/data/reaction_repository.dart';
import 'package:petbridge/features/chat/presentation/widgets/reaction_bar.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';
import 'chat_fixtures.dart';
import 'fake_reactions.dart';

void main() {
  late FakeReactionRepository repo;

  setUp(() => repo = FakeReactionRepository());

  Future<void> pump(WidgetTester tester) => pumpLocalized(
    tester,
    const Scaffold(
      body: ReactionBar(roomId: kRoom, messageId: 'n1'),
    ),
    overrides: [
      sessionControllerProvider.overrideWith(
        () => FakeSessionController(
          const SessionReady(Me(id: kMe, onboarded: true, ageBand: '18_plus')),
        ),
      ),
      reactionRepositoryProvider.overrideWithValue(repo),
      realtimeFramesProvider.overrideWithValue(const Stream.empty()),
    ],
  );

  testWidgets('shows only nonzero emojis plus the add button', (tester) async {
    repo.answer = {
      'n1': [const Reaction('thumbs_up', 3), const Reaction('joy', 1)],
    };
    await pump(tester);
    expect(repo.loads, [
      ['n1'],
    ]);
    expect(find.text('👍 3'), findsOneWidget);
    expect(find.text('😂 1'), findsOneWidget);
    expect(find.textContaining('❤️'), findsNothing);
    expect(find.byTooltip(en.chat_reaction_add), findsOneWidget);
  });

  testWidgets('the picker has the six and a pick is sent', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip(en.chat_reaction_add));
    await tester.pumpAndSettle();
    for (final e in reactionEmojis.values) {
      expect(find.text(e), findsOneWidget);
    }
    await tester.tap(find.text('🙏'));
    await tester.pumpAndSettle();
    expect(repo.sets, [('n1', 'pray', true)]);
    expect(find.text('🙏 1'), findsOneWidget);
  });

  testWidgets('tapping a chip of mine takes it off', (tester) async {
    repo.answer = {
      'n1': [const Reaction('heart', 2, mine: true)],
    };
    await pump(tester);
    await tester.tap(find.text('❤️ 2'));
    await tester.pumpAndSettle();
    expect(repo.sets, [('n1', 'heart', false)]);
    expect(find.text('❤️ 1'), findsOneWidget);
  });

  testWidgets('a refused tap is undone and says why', (tester) async {
    repo
      ..answer = {
        'n1': [const Reaction('heart', 2, mine: true)],
      }
      ..fail = const AppFailure('NETWORK');
    await pump(tester);
    await tester.tap(find.text('❤️ 2'));
    await tester.pumpAndSettle();
    expect(find.text('❤️ 2'), findsOneWidget);
    expect(find.text(en.err_NETWORK), findsOneWidget);
  });
}
