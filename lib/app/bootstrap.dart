import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/app.dart';
import 'package:petbridge/features/auth/application/session_controller.dart';
import 'package:petbridge/features/chat/data/chat_database.dart';
import 'package:petbridge/features/widget/background/widget_background.dart';

/// Connects the features to each other. Pass to the root [ProviderScope].
final List<Override> appOverrides = [
  ...authNetworkOverrides,
  onLogoutProvider.overrideWith(
    (ref) => ref.watch(chatDatabasesProvider).delete,
  ),
];

/// Wires global setup, then starts the app inside a [ProviderScope].
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Silent `widget.refresh` pushes while the app is closed (F5b).
  FirebaseMessaging.onBackgroundMessage(widgetBackgroundHandler);
  runApp(ProviderScope(overrides: appOverrides, child: const PetBridgeApp()));
}
