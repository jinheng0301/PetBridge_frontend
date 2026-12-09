import 'dart:async';

import 'package:dio/dio.dart';
import 'package:petbridge/core/monitoring/crash_reporter.dart';
import 'package:petbridge/core/network/app_failure.dart';

/// Reports request failures nobody planned for: a 5xx or an error the app
/// could not read. Offline (`NETWORK`) and the backend's 4xx business errors
/// are normal and stay out of Crashlytics. Goes after `ErrorMapInterceptor`.
class CrashReportInterceptor extends Interceptor {
  new(this._reporter);

  final CrashReporter _reporter;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final f = AppFailure.from(err);
    final status = f.status ?? 0;
    if (status >= 500 || (f.code == AppFailure.unknown && status != 426)) {
      unawaited(_reporter.recordFailure(f).catchError((Object _) {}));
    }
    handler.next(err);
  }
}
