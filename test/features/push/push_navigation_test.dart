import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/router/app_router.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/features/push/application/in_app_banner.dart';
import 'package:petbridge/features/push/application/push_taps.dart';

/// The real router: pages opened with push sit over the tabs.
void main() {
  late GoRouter router;
  late ProviderContainer container;

  Future<void> pump(WidgetTester tester) async {
    router = GoRouter(
      initialLocation: Routes.homeChat,
      routes: [
        GoRoute(path: Routes.home, builder: (_, _) => const Text('ROOM')),
        GoRoute(path: Routes.homeChat, builder: (_, _) => const Text('CHAT')),
        GoRoute(path: Routes.roomDm, builder: (_, _) => const Text('DM')),
        GoRoute(path: Routes.roomNotice, builder: (_, _) => const Text('NOTE')),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [routerProvider.overrideWithValue(router)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    container = ProviderScope.containerOf(tester.element(find.text('CHAT')));
  }

  testWidgets('the current location is the pushed page', (tester) async {
    await pump(tester);
    unawaited(router.push(Routes.dmPath('r1', 'mika')));
    await tester.pumpAndSettle();
    expect(
      container.read(currentLocationProvider)(),
      Routes.dmPath('r1', 'mika'),
    );
  });

  testWidgets('opening a letter keeps the chat list to go back to', (
    tester,
  ) async {
    await pump(tester);
    router.go(Routes.home);
    await tester.pumpAndSettle();
    container.read(pushNavigateProvider)(Routes.dmPath('r1', 'mika'));
    await tester.pumpAndSettle();
    expect(find.text('DM'), findsOneWidget);
    expect(router.canPop(), isTrue);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('CHAT'), findsOneWidget);
  });

  testWidgets('room events still go to the room tab', (tester) async {
    await pump(tester);
    container.read(pushNavigateProvider)(Routes.home);
    await tester.pumpAndSettle();
    expect(find.text('ROOM'), findsOneWidget);
  });
}
