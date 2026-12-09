import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/app/router/routes.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';

/// Release builds show this where a widget failed to build, instead of a
/// grey box (`ErrorWidget.builder`, F6 spec 6.3). The error itself has
/// already gone to Crashlytics through `FlutterError.onError`.
///
/// It may be built anywhere, even outside a [Localizations] or a router, so
/// both are optional here.
class ErrorFallback extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final router = GoRouter.maybeOf(context);
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 8),
              Text(
                l?.error_fallback_title ?? 'Something went wrong here',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              if (router != null && l != null) ...[
                const SizedBox(height: 8),
                TextButton(
                  key: const Key('error-fallback-home'),
                  onPressed: () => router.go(Routes.home),
                  child: Text(l.error_fallback_home),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
