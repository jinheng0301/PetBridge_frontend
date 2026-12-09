import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/core/monitoring/crash_reporter.dart';
import 'package:petbridge/features/room/application/rooms_provider.dart';

/// Tags crash reports with the ready user's backend id, and clears it on
/// sign-out (F6 spec 6.3). Kept alive by the root widget.
final crashUserSyncProvider = Provider<void>((ref) {
  final id = ref.watch(readyUserIdProvider);
  unawaited(
    ref.read(crashReporterProvider).setUser(id).catchError((Object _) {}),
  );
});
