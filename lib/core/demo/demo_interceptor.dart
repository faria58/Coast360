import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

import 'demo_backend.dart';

/// Answers every request from [DemoBackend] instead of the network.
///
/// Added **last** on each client, so the app's own interceptors still run
/// first — the bearer is attached, a session is renewed by signing in again —
/// and the reply then flows back through them as a normal response.
///
/// With no network interface up it fails the request as a connection error,
/// exactly as Dio would, so airplane mode still exercises the offline paths.
class DemoInterceptor extends Interceptor {
  DemoInterceptor(this._backend, {Future<bool> Function()? isOnline})
    : _isOnline = isOnline ?? _deviceOnline;

  final DemoBackend _backend;
  final Future<bool> Function() _isOnline;

  static Future<bool> _deviceOnline() async {
    final results = await Connectivity().checkConnectivity();
    return results.any((r) => r != ConnectivityResult.none);
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!await _isOnline()) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          message: 'Demo mode: the device is offline.',
        ),
        true,
      );
      return;
    }

    final reply = await _backend.handle(options);
    handler.resolve(
      Response<dynamic>(
        requestOptions: options,
        statusCode: reply.status,
        data: reply.body,
      ),
      true,
    );
  }
}
