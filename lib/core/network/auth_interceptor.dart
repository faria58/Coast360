import 'dart:async';

import 'package:dio/dio.dart';

import 'session_renewer.dart';
import 'token_store.dart';

/// Attaches the bearer token to data-API requests and keeps the session alive
/// across a working day.
///
/// Two details this API forces:
///
/// * The token goes in `Authorization: Bearer <token>`. A raw `Token: <token>`
///   header returns 401 — an earlier version of the API notes had these
///   reversed, so it is worth not "fixing" back.
/// * Tokens last 3h20m, which is shorter than a field officer's shift. Renewal
///   is silent and proactive rather than waiting for a 401, because the officer
///   is usually mid-route when it would fire.
///
/// Renewals are serialised through [_renewal]: a sync issues one request per
/// register, and without a shared lock each would independently notice the
/// expiry and start its own login.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(
    this._tokenStore,
    this._renewer, {
    this.dataClient = false,
  });

  final TokenStore _tokenStore;
  final SessionRenewer _renewer;

  /// True for the port-802 data client, whose API validates tokens with a
  /// *different* signing key than the module-scoped [StoredSession.token] and
  /// would reject it with "The signature key was not found". That API accepts
  /// the raw `account/login` token [StoredSession.rawToken].
  final bool dataClient;

  Future<StoredSession?>? _renewal;

  /// The bearer for this client: the raw login token on the data API, the
  /// module-scoped session token everywhere else.
  String _bearer(StoredSession session) =>
      dataClient ? (session.rawToken ?? session.refreshToken) : session.refreshToken;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    var session = await _tokenStore.read();

    if (session != null && session.needsRenewal) {
      session = await _renewOnce(session);
    }

    if (session != null) {
      options.headers['Authorization'] = 'Bearer ${_bearer(session)}';
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final status = err.response?.statusCode;
    final isAuthFailure = status == 401 || status == 403;

    // `_retried` guards against a renewal loop: if the freshly minted token is
    // also rejected, the problem is not staleness and retrying forever would
    // hammer the login endpoint.
    final alreadyRetried = err.requestOptions.extra['_retried'] == true;

    if (!isAuthFailure || alreadyRetried) {
      return handler.next(err);
    }

    final current = await _tokenStore.read();
    if (current == null) {
      await _renewer.handleSessionLost();
      return handler.next(err);
    }

    final renewed = await _renewOnce(current);
    if (renewed == null) {
      await _renewer.handleSessionLost();
      return handler.next(err);
    }

    try {
      final options = err.requestOptions
        ..headers['Authorization'] = 'Bearer ${_bearer(renewed)}'
        ..extra['_retried'] = true;

      // A fresh Dio avoids re-entering this interceptor on the retry.
      final response = await Dio().fetch<dynamic>(options);
      return handler.resolve(response);
    } on DioException catch (retryError) {
      return handler.next(retryError);
    }
  }

  /// Runs at most one renewal at a time; concurrent callers await the same one.
  Future<StoredSession?> _renewOnce(StoredSession expiring) {
    return _renewal ??= _renewer.renew(expiring).whenComplete(() {
      _renewal = null;
    });
  }
}
