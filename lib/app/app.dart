import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/analytics_user_props.dart';
import 'package:petbridge/app/crash_user_sync.dart';
import 'package:petbridge/app/router/app_router.dart';
import 'package:petbridge/app/theme/app_theme.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/chat/application/chat_sender.dart';
import 'package:petbridge/features/chat/application/chat_sync.dart';
import 'package:petbridge/features/onboarding/application/ui_locale.dart';
import 'package:petbridge/features/push/application/device_registrar.dart';
import 'package:petbridge/features/push/application/push_startup.dart';
import 'package:petbridge/features/push/application/push_taps.dart';
import 'package:petbridge/features/push/presentation/in_app_banner_view.dart';
import 'package:petbridge/features/room/application/realtime_coordinator.dart';
import 'package:petbridge/features/widget/application/widget_driver.dart';
import 'package:petbridge/shared/widgets/force_update_page.dart';

/// Localization delegates for the app. The material and cupertino ones
/// come from `material_ui` / `cupertino_ui`; gen-l10n's default list uses
/// `flutter_localizations`' versions, which those packages' widgets do not
/// read, so AppBar etc. would fail in every language but English.
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates = [
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

/// Root widget: router, theme, the UI language and the in-app banner. Also
/// keeps the realtime coordinator (socket, room subscriptions, lifecycle),
/// the chat sync, the chat sender, the push setup, the device registration
/// the notification-tap routing, the home screen widget sync and the crash
/// report user tag and the analytics user properties alive.
class PetBridgeApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref
      ..watch(realtimeCoordinatorProvider)
      ..watch(chatSyncProvider)
      ..watch(chatSenderProvider)
      ..watch(pushStartupProvider)
      ..watch(deviceRegistrarProvider)
      ..watch(pushTapRouterProvider)
      ..watch(widgetDriverProvider)
      ..watch(crashUserSyncProvider)
      ..watch(analyticsUserPropsProvider);
    return MaterialApp.router(
      routerConfig: ref.watch(routerProvider),
      debugShowCheckedModeBanner: false,
      locale: ref.watch(uiLocaleProvider),
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => _ClampTextScale(
        child: UpgradeGate(child: InAppBannerHost(child: child!)),
      ),
    );
  }
}

/// Keeps system font scaling within 0.8–1.3 so layouts stay usable.
class _ClampTextScale extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(
        textScaler: media.textScaler.clamp(
          minScaleFactor: 0.8,
          maxScaleFactor: 1.3,
        ),
      ),
      child: child,
    );
  }
}
