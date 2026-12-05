import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/core/clock.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/features/settings/data/export_repository.dart';
import 'package:share_plus/share_plus.dart';

/// How an export ended, for the page to word.
enum ExportResult {
  /// Handed to the share sheet.
  done,

  /// Another export was still running; nothing happened.
  ignored,

  /// 429 `export_hourly`.
  hourly,

  /// 503 `NOT_READY`: too many exports at once.
  busy,

  /// The account is gone; the app already signs out, so say nothing.
  handled,

  /// Anything else, including a cut-off file.
  failed,
}

/// Hands a finished export to the system share sheet.
final exportSinkProvider = Provider<Future<void> Function(File file)>(
  (ref) =>
      (file) => SharePlus.instance.share(
        ShareParams(files: [XFile(file.path, mimeType: 'application/json')]),
      ),
);

/// "Export my data" (frontend TRD 11.8). The state is `true` while an
/// export runs; a second tap meanwhile is ignored. Never retried by itself.
class ExportController extends Notifier<bool> {
  @override
  bool build() => false;

  Future<ExportResult> run() async {
    if (state) return ExportResult.ignored;
    state = true;
    File? file;
    try {
      file = await ref
          .read(exportRepositoryProvider)
          .download(now: ref.read(clockProvider)());
      await ref.read(exportSinkProvider)(file);
      return ExportResult.done;
    } on AppFailure catch (f) {
      return switch (f) {
        AppFailure(code: 'RATE_LIMITED', :final details)
            when details['reason'] == 'export_hourly' =>
          ExportResult.hourly,
        AppFailure(code: 'NOT_READY') => ExportResult.busy,
        AppFailure(code: 'ACCOUNT_DISABLED') => ExportResult.handled,
        _ => ExportResult.failed,
      };
    } on Object catch (e) {
      debugPrint('export: $e');
      return ExportResult.failed;
    } finally {
      try {
        if (file != null && file.existsSync()) file.deleteSync();
      } on FileSystemException {
        // The temp directory is cleaned by the system anyway.
      }
      if (ref.mounted) state = false;
    }
  }
}

final exportControllerProvider = NotifierProvider<ExportController, bool>(
  ExportController.new,
);
