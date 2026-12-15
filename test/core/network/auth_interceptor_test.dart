import 'dart:typed_data';

import 'package:coast_mfi/core/network/auth_interceptor.dart';
import 'package:coast_mfi/core/network/session_renewer.dart';
import 'package:coast_mfi/core/network/token_store.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _NoopRenewer implements SessionRenewer {
  @override
  Future<StoredSession?> renew(StoredSession expired) async => expired;

  @override
  Future<void> handleSessionLost() async {}
}

/// Answers 200 so the test never leaves the process: flutter_test blocks real
/// HTTP with a 400. The interceptor is what we exercise, not the transport.
class _EchoAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
        '{"statusCode":200,"message":"","data":null}',
        200,
        headers: const {
          'content-type': ['application/json; charset=utf-8'],
        },
      );

  @override
  void close({bool force = false}) {}
}

Dio _client(AuthInterceptor interceptor) {
  final dio = Dio(BaseOptions(baseUrl: 'http://coast.local/api/v1/'));
  dio.interceptors.add(interceptor);
  dio.httpClientAdapter = _EchoAdapter();
  return dio;
}

/// Registers a session and returns the `Authorization` header [AuthInterceptor]
/// attaches to a request routed through it.
Future<String> _authorizedHeader(AuthInterceptor interceptor) async {
  final store = TokenStore(FlutterSecureStorage());
  await store.save(
    StoredSession(
      refreshToken: 'module-token',
      issuedAt: DateTime.now(),
      userId: '4899',
      password: 'x',
      rawToken: 'raw-login-token',
      moduleId: 4,
      moduleRoleId: 27,
    ),
  );

  final dio = _client(interceptor);
  final response = await dio.get<dynamic>(
    'BulkProcess/Export',
    options: Options(responseType: ResponseType.plain),
  );
  return response.requestOptions.headers['Authorization'] as String;
}

/// The port-802 data API validates a *different* signing key than the
/// module-scoped token — this was reproduced live as a 401 ("The signature key
/// was not found") against a freshly minted module token, while the raw login
/// token returned 200. The data client must therefore send `rawToken`, and the
/// member client the module-scoped `token`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('the data client (port 802) sends the raw login token', () async {
    final header = await _authorizedHeader(
      AuthInterceptor(TokenStore(FlutterSecureStorage()), _NoopRenewer(),
          dataClient: true),
    );
    expect(header, 'Bearer raw-login-token');
  });

  test('the member client (port 800) sends the module-scoped token', () async {
    final header = await _authorizedHeader(
      AuthInterceptor(TokenStore(FlutterSecureStorage()), _NoopRenewer()),
    );
    expect(header, 'Bearer module-token');
  });

  test('a legacy data session without a raw token falls back to session token',
      () async {
    final store = TokenStore(FlutterSecureStorage());
    // No rawToken: an older build persisted the session before this field
    // existed. The data client must still be able to authenticate.
    await store.save(
      StoredSession(
        refreshToken: 'module-token',
        issuedAt: DateTime.now(),
        userId: '4899',
        password: 'x',
        moduleId: 4,
        moduleRoleId: 27,
      ),
    );

    final dio = _client(AuthInterceptor(store, _NoopRenewer(), dataClient: true));
    final response = await dio.get<dynamic>(
      'BulkProcess/Export',
      options: Options(responseType: ResponseType.plain),
    );
    expect(
      response.requestOptions.headers['Authorization'] as String,
      'Bearer module-token',
    );
  });
}