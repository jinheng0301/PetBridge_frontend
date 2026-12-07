import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petbridge/app/app.dart';
import 'package:petbridge/core/storage/prefs_store.dart';
import 'package:petbridge/core/storage/secure_store.dart';
import 'package:petbridge/features/auth/presentation/login_page.dart';
import 'package:petbridge/features/chat/application/chat_sender.dart';
import 'package:petbridge/features/chat/application/chat_sync.dart';
import 'package:petbridge/features/chat/data/chat_store.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/features/widget/application/widget_driver.dart';

import '../helpers/fakes.dart';
import '../helpers/widget_overrides.dart';

void main() {
  testWidgets('app boots with en locale and lands on login without tokens', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          secureStoreProvider.overrideWithValue(MemorySecureStore()),
          prefsStoreProvider.overrideWithValue(stubPrefs()),
          // No real socket in widget tests.
          wsClientProvider.overrideWithValue(null),
          ...widgetOverrides(),
        ],
        child: const PetBridgeApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.text('PetBridge'), findsWidgets);
    // Kept alive for as long as the app runs.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(PetBridgeApp)),
    );
    expect(container.read(realtimeCoordinatorProvider.exists), isTrue);
    expect(container.read(chatSyncProvider.exists), isTrue);
    expect(container.read(chatSenderProvider.exists), isTrue);
    expect(container.read(chatStoreProvider.exists), isTrue);
    expect(container.read(widgetDriverProvider.exists), isTrue);
  });
}
