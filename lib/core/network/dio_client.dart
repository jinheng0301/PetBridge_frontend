import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petbridge/config/env.dart';
import 'package:petbridge/core/app_version.dart';
import 'package:petbridge/core/monitoring/crash_report_interceptor.dart';
import 'package:petbridge/core/monitoring/crash_reporter.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/network/interceptors/account_state_interceptor.dart';
import 'package:petbridge/core/network/interceptors/app_version_interceptor.dart';
import 'package:petbridge/core/network/interceptors/auth_interceptor.dart';
import 'package:petbridge/core/network/interceptors/device_id_interceptor.dart';
import 'package:petbridge/core/network/interceptors/error_map_interceptor.dart';
import 'package:petbridge/core/network/token_refresher.dart';
import 'package:petbridge/core/storage/install_id.dart';
import 'package:petbridge/core/storage/secure_store.dart';
import 'package:petbridge/core/upgrade_required.dart';

/// Generated clients already put `/api/v1` in every path, so Dio's base
/// URL is only the scheme, host and port of [Env.apiBaseUrl].
String apiOrigin(String apiBaseUrl) => Uri.parse(apiBaseUrl).origin;

Dio buildDio({
  required SecureStore store,
  required TokenRefresher refresher,
  required String appVersion,
  CrashReporter crashReporter = const NoopCrashReporter(),
  Future<String> Function()? installId,
  void Function()? onUpgradeRequired,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: apiOrigin(Env.apiBaseUrl),
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
  dio.interceptors.addAll([
    AppVersionInterceptor(appVersion, onUpgradeRequired ?? () {}),
    if (installId != null) DeviceIdInterceptor(installId),
    AuthInterceptor(refresher: refresher, retryDio: dio, store: store),
    ErrorMapInterceptor(),
    CrashReportInterceptor(crashReporter),
    AccountStateInterceptor(refresher: refresher),
    // Bodies stay out of logs (requestBody/responseBody default to false).
    if (kDebugMode) LogInterceptor(),
  ]);
  return dio;
}

/// How tokens get refreshed. The auth feature overrides this (Task 6);
/// until then a 401 simply expires the session.
final refreshFnProvider = Provider<RefreshFn>(
  (ref) =>
      (_) async => throw const AppFailure('UNAUTHORIZED', status: 401),
);

/// Called once when a refresh fails. The auth feature overrides this.
final onSessionExpiredProvider = Provider<void Function(SessionEnd reason)>(
  (ref) => (_) {},
);

final dioProvider = Provider<Dio>((ref) {
  final dio = buildDio(
    store: ref.watch(secureStoreProvider),
    refresher: ref.watch(tokenRefresherProvider),
    appVersion: ref.watch(appVersionProvider),
    crashReporter: ref.watch(crashReporterProvider),
    onUpgradeRequired: () =>
        ref.read(upgradeRequiredProvider.notifier).trigger(),
    installId: () => ref.read(installIdProvider.future),
  );
  ref.onDispose(dio.close);
  return dio;
});
