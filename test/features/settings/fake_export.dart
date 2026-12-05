import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/misc.dart';
import 'package:petbridge/features/settings/application/export_controller.dart';
import 'package:petbridge/features/settings/data/export_repository.dart';

/// An [ExportRepository] whose download finishes when [gate] completes.
/// The completer is made on first use, inside the test's zone, so its
/// completion is delivered under fake time.
class FakeExportRepository implements ExportRepository {
  Completer<File>? _gate;
  Completer<File> get gate => _gate ??= Completer<File>();
  int calls = 0;

  @override
  Future<File> download({required DateTime now}) {
    calls++;
    return gate.future;
  }
}

List<Override> exportOverrides(FakeExportRepository repo, List<File> shared) =>
    [
      exportRepositoryProvider.overrideWithValue(repo),
      exportSinkProvider.overrideWithValue((f) async => shared.add(f)),
    ];
