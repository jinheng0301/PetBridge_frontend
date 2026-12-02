import 'dart:async';

import 'package:dio/dio.dart';
import 'package:petbridge/core/network/app_failure.dart';
import 'package:petbridge/core/network/token_refresher.dart';

/// Ends the session when the server says the account is in its deletion
/// grace period (403 `ACCOUNT_PENDING_DELETION`): another device asked for
/// the deletion, so every refresh token is already revoked. The error still
/// reaches the caller. Runs after `ErrorMapInterceptor`.
class AccountStateInterceptor extends Interceptor {
  new({required this._refresher});

  final TokenRefresher _refresher;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final failure = err.error;
    if (failure is AppFailure && failure.code == pendingDeletionCode) {
      unawaited(_refresher.endSession(SessionEnd.pendingDeletion));
    }
    handler.next(err);
  }

  static const pendingDeletionCode = 'ACCOUNT_PENDING_DELETION';
}
