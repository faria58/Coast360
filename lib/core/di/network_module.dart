import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

import '../demo/demo_backend.dart';
import '../demo/demo_interceptor.dart';
import '../demo/demo_mode.dart';
import '../network/api_config.dart';
import '../network/auth_challenge_retry_interceptor.dart';
import '../network/auth_interceptor.dart';
import '../network/session_renewer.dart';
import '../network/token_store.dart';
import '../network/trusted_certificates.dart';

/// Builds the HTTP clients.
///
/// They are separate instances rather than one client with a switchable base
/// URL: the auth, data and member APIs sit on different ports or under
/// different auth regimes, and a request that lands on the wrong port fails with
/// a 404 that looks identical to a genuinely missing endpoint. Keeping them
/// apart makes that mistake impossible to make at a call site.
@module
abstract class NetworkModule {
  /// Pinned to flutter_secure_storage 10.x: version 11 compiles against Android
  /// SDK 37, which this toolchain's AGP (8.11) cannot resolve — the installed
  /// platform is named `android-37.0` and AGP looks for `android-37`. Revisit
  /// when AGP is bumped to a release that understands minor SDK versions.
  ///
  /// Defaults are correct on this version; `encryptedSharedPreferences` is
  /// deprecated and ignored, with data migrated to custom ciphers on first
  /// access.
  @lazySingleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage();

  /// Auth API, port 800.
  ///
  /// Carries no [AuthInterceptor] on purpose — login is what mints the token,
  /// so attaching an interceptor that renews via login would be circular.
  @Named(ApiConfig.authClient)
  @lazySingleton
  Dio authDio() => _demo(_baseDio(ApiConfig.authBaseUrl));

  /// Bulk/collection API, port 802. Everything here needs a bearer token.
  ///
  /// Two interceptors: [AuthInterceptor] attaches/mints the session before a
  /// request and renews on a thrown [DioException]; [AuthChallengeRetryInterceptor]
  /// recovers a 401/403 that arrives as a *normal response* (this API never
  /// lets a non-2xx reach the error path because of `validateStatus`).
  ///
  /// Both run in `dataClient` mode, because this API validates with a signing
  /// key that matches the raw login token, not the module-scoped one — sending
  /// the session token here yields 401 "The signature key was not found".
  @Named(ApiConfig.dataClient)
  @lazySingleton
  Dio dataDio(TokenStore tokenStore, SessionRenewer renewer) => _demo(
    _baseDio(ApiConfig.dataBaseUrl)
      ..interceptors.addAll([
        AuthInterceptor(tokenStore, renewer, dataClient: true),
        AuthChallengeRetryInterceptor(tokenStore, renewer, dataClient: true),
      ]),
  );

  /// Member API, port 802. Everything here needs a bearer token.
  /// Runs in `dataClient: true` mode because port 802 validates against the
  /// raw login token [StoredSession.rawToken].
  @Named(ApiConfig.memberClient)
  @lazySingleton
  Dio memberDio(TokenStore tokenStore, SessionRenewer renewer) => _demo(
    _baseDio(ApiConfig.memberBaseUrl)
      ..interceptors.addAll([
        AuthInterceptor(tokenStore, renewer, dataClient: true),
        AuthChallengeRetryInterceptor(tokenStore, renewer, dataClient: true),
      ]),
  );

  /// In demo mode, every request on this client is answered on the device
  /// (see [demoMode]). Added last, so the app's own interceptors still run.
  static Dio _demo(Dio dio) {
    if (demoMode) dio.interceptors.add(DemoInterceptor(DemoBackend.instance));
    return dio;
  }

  static Dio _baseDio(String baseUrl) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        contentType: Headers.jsonContentType,
        // Identifies the mobile client to the backend on every request.
        headers: const {'ClientId': ApiConfig.clientId},
        // Let every response through to the repository layer. This API reports
        // real failures with a 404 body (`{"message": "Wrong password."}`), so
        // treating non-2xx as a transport error would throw away the reason.
        validateStatus: (_) => true,
      ),
    );

    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: false,
          // Secrets must never reach a device log: the login post carries the
          // password in plain JSON and the module handshake puts the raw token
          // in the query string. Everything else is logged normally.
          logPrint: (message) => debugPrint(redactLogLine(message)),
        ),
      );
    }

    // Configure strictly isolated TLS verification:
    // Only COAST Dio instances use this SecurityContext containing Sectigo Root R46.
    // The global Dart VM SecurityContext.defaultContext is completely untouched.
    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient(context: getCoastSecurityContext());
        // Enforce strict TLS certificate verification:
        // Any certificate that does not cryptographically validate against
        // the trusted roots is unconditionally rejected.
        client.badCertificateCallback = (cert, host, port) => false;
        return client;
      },
    );

    return dio;
  }
}

/// `"password": "…"`, `"token": "…"`, `"authToken": "…"`, `secret`, … inside a
/// JSON text body. Any field name ending in `token` is treated as secret.
final RegExp _jsonSecret = RegExp(
  r'''("(?:password|pass|passcode|secret|client[_-]?secret|api[_-]?key|[a-z0-9_-]*token)"\s*:\s*")[^"]*(")''',
  caseSensitive: false,
);

/// `?token=…&authKey=…` inside a logged URL.
final RegExp _querySecret = RegExp(
  r'''([?&](?:token|refreshToken|authToken|auth[_-]?(?:token|refreshToken)|api[_-]?key|secret)=)[^&\s]+''',
  caseSensitive: false,
);

/// The same secrets in a request body that is still a Dart map. Dio's
/// `LogInterceptor` prints `options.data` with `toString()`, so the login post
/// logs as `{userId: 4899, password: …}` — unquoted, and invisible to
/// [_jsonSecret].
final RegExp _mapSecret = RegExp(
  r'''([{,]\s*(?:password|pass|passcode|secret|client[_-]?secret|api[_-]?key|[a-z0-9_-]*token)\s*:\s*)[^,}]*''',
  caseSensitive: false,
);

/// The bearer on a logged request header, ` Authorization: Bearer …`.
final RegExp _bearerSecret = RegExp(
  r'''(authorization\s*:\s*(?:bearer\s+)?)\S+''',
  caseSensitive: false,
);

/// Blanks out secret values before a dio log line reaches the console.
@visibleForTesting
String redactLogLine(Object message) {
  final text = message.toString();
  return text
      .replaceAllMapped(_jsonSecret, (m) => '${m.group(1)}***${m.group(2)}')
      .replaceAllMapped(_mapSecret, (m) => '${m.group(1)}***')
      .replaceAllMapped(_querySecret, (m) => '${m.group(1)}***')
      .replaceAllMapped(_bearerSecret, (m) => '${m.group(1)}***');
}
