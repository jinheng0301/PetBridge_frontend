import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:petbridge/core/l10n/app_localizations.dart';
import 'package:petbridge/features/settings/application/export_controller.dart';

/// What to tell the user after an export, or `null` for nothing.
String? exportMessage(AppLocalizations l, ExportResult r) => switch (r) {
  ExportResult.done || ExportResult.ignored || ExportResult.handled => null,
  ExportResult.hourly => l.export_hourly,
  ExportResult.busy => l.export_busy,
  ExportResult.failed => l.export_failed,
};

/// Runs "export my data" and reports the outcome in a snackbar.
Future<void> exportMyData(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final result = await ref.read(exportControllerProvider.notifier).run();
  final message = exportMessage(l, result);
  if (message != null) {
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}

/// The small spinner shown while an export runs.
const exportProgress = SizedBox.square(
  key: Key('export-progress'),
  dimension: 18,
  child: CircularProgressIndicator(strokeWidth: 2),
);
