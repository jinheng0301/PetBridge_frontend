import 'package:petbridge/core/monitoring/crash_reporter.dart';
import 'package:petbridge/core/network/app_failure.dart';

/// Records what would go to Crashlytics.
class FakeCrashReporter implements CrashReporter {
  final users = <String?>[];
  final failures = <AppFailure>[];

  @override
  Future<void> setUser(String? id) async => users.add(id);

  @override
  Future<void> recordFailure(AppFailure f) async => failures.add(f);
}
