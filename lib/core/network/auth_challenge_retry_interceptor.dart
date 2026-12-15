import 'dart:async';

import 'package:dio/dio.dart';

import 'session_renewer.dart';
import 'token_store.dart';

/// Retries an authenticated request once after the API answers with a 401/403
/// *as a normal response*.
///
/// The COAST server is normally spoken to through clients built with
/// `validateStatus: (_) => true`, so a rejected token does **not** throw a
/// [DioException] — it arrives as a plain [Response] with status 401 and a
/// `www-authenticate: Bearer error="invalid_token"` header. That case is
/// invisible to [AuthInterceptor], whose renewal only runs in `onError` and
/// `onRequest`.
///
/// The realistic trigger is a stale session: the officer signed in against one
/// host (or a previous signing-key rotation) and the stored token — valid but
/// not near its 3h20m clock expiry — is sent as-is. This interceptor catches
/// the 401, silently re-logs-in with the stored credentials, and replays the
/// request once with the fresh token. A replay the server still rejects falls
/// back to the original response, so the caller reports a normal
/// `unauthorised` failure instead of crashing or looping.
///
/// Safeguards:
/// * the single `_retried` flag on the retried request stops any second loop;
/// * a renewal that fails (bad stored credentials, offline login) falls through
///   to the original response — the officer is *not* silently logged out here,
///   that decision stays with the error-handling path that sees a real
///   DioException.
class AuthChallengeRetryInterceptor extends Interceptor {
  AuthChallengeRetryInterceptor(
    this._tokenStore,
    this._renewer, {
    this.dataClient = false,
  });

  final TokenStore _tokenStore;
  final SessionRenewer _renewer;

  /// True for the port-802 data client: that API validates with a different
  /// signing key than the module-scoped token, and accepts the raw
  /// `account/login` token [StoredSession.rawToken] instead.
  final bool dataClient;

  Future<StoredSession?>? _renewal;

  /// The bearer for this client — see [AuthInterceptor].
  String _bearer(StoredSession session) =>
      dataClient ? (session.rawToken ?? session.refreshToken) : session.refreshToken;

  @override
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    final status = response.statusCode;
    final isChallenge = status == 401 || status == 403;
    final alreadyRetried = response.requestOptions.extra['_retried'] == true;

    if (!isChallenge || alreadyRetried) {
      return handler.next(response);
    }

    final session = await _tokenStore.read();
    if (session == null) {
      return handler.next(response);
    }

    final renewed = await (_renewal ??=
        _renewer.renew(session).whenComplete(() => _renewal = null));
    if (renewed == null) {
      return handler.next(response);
    }

    try {
      final options = response.requestOptions
        ..headers['Authorization'] = 'Bearer ${_bearer(renewed)}'
        ..extra['_retried'] = true;

      // A fresh Dio avoids re-entering this (or the auth) interceptor on the
      // retry.
      final retried = await Dio().fetch<dynamic>(options);
      return handler.resolve(retried);
    } on DioException {
      return handler.next(response);
    }
  }
}