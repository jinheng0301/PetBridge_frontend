import 'package:dio/dio.dart';

/// Puts `X-Device-ID` on login requests only, so the backend can tie the
/// session to this installation and clear its push token on logout.
class DeviceIdInterceptor extends Interceptor {
  new(this._installId);

  final Future<String> Function() _installId;

  static const header = 'X-Device-ID';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.path.contains('/auth/login/')) {
      try {
        options.headers[header] = await _installId();
      } on Object {
        // Logging in matters more than the header.
      }
    }
    handler.next(options);
  }
}
