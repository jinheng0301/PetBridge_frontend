import 'package:dio/dio.dart';

/// Sends the app's version on every request (`X-App-Version`) and reports a
/// 426 `UPGRADE_REQUIRED` (backend TRD ch. 8): the app is too old to use.
class AppVersionInterceptor extends Interceptor {
  new(this.version, this.onUpgradeRequired);

  static const header = 'X-App-Version';

  final String version;
  final void Function() onUpgradeRequired;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers[header] = version;
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 426) onUpgradeRequired();
    handler.next(err);
  }
}
