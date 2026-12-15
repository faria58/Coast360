import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

import 'api_config.dart';

/// A stored session token plus the credentials needed to silently renew it.
class StoredSession {
  const StoredSession({
    required this.refreshToken,
    required this.issuedAt,
    required this.userId,
    required this.password,
    this.authToken,
    this.rawToken,
    this.moduleId,
    this.moduleRoleId,
  });

  /// The bearer token attached to API requests. For a field session this is
  /// the *module-scoped* token from `account/RefreshTokenWithModuleMenu`, not
  /// the raw `account/login` token — the member API rejects the latter.
  final String refreshToken;
  final DateTime issuedAt;
  final String userId;

  /// Held so the app can re-authenticate mid-shift without interrupting the
  /// officer. The API offers no refresh-token endpoint, so a stored credential
  /// is the only way to renew — which is why this lives in encrypted storage
  /// and nowhere else.
  final String password;

  /// The second JWT from `account/login`. The web client attaches it (and only
  /// it) to the token-management endpoints (`RefreshTokenWithModuleMenu`,
  /// `OfficeSwitchingToken`, …), so this app does the same when re-scoping.
  final String? authToken;

  /// The *raw* `account/login` token. The data API on port 802 validates with
  /// a different signing key than the module-scoped [token], and rejects the
  /// latter with "The signature key was not found" — it accepts this one.
  final String? rawToken;

  /// Which module (and its role) the session token is scoped to. Retained so
  /// silent renewal can re-scope without re-deriving from a login response.
  final int? moduleId;
  final int? moduleRoleId;

  DateTime get expiresAt => issuedAt.add(ApiConfig.tokenLifetime);

  /// True once the token is close enough to expiry that it should be renewed
  /// before being used again.
  bool get needsRenewal =>
      DateTime.now().isAfter(expiresAt.subtract(ApiConfig.tokenRefreshMargin));

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

/// Encrypted persistence for the session.
///
/// Backed by `flutter_secure_storage`, which uses EncryptedSharedPreferences on
/// Android — the reason `minSdk` is 23.
@lazySingleton
class TokenStore {
  TokenStore(this._storage);

  final FlutterSecureStorage _storage;

  static const _kToken = 'session_token';
  static const _kIssuedAt = 'session_issued_at';
  static const _kUserId = 'session_user_id';
  static const _kPassword = 'session_password';
  static const _kAuthToken = 'session_auth_token';
  static const _kRawToken = 'session_raw_token';
  static const _kModuleId = 'session_module_id';
  static const _kModuleRoleId = 'session_module_role_id';

  StoredSession? _cached;

  /// In-memory copy, so the interceptor doesn't hit encrypted storage on every
  /// request during a sync of dozens of calls.
  StoredSession? get current => _cached;

  Future<StoredSession?> read() async {
    if (_cached != null) return _cached;

    final values = await _storage.readAll();
    final refreshToken = values[_kToken];
    final issuedAtRaw = values[_kIssuedAt];
    final userId = values[_kUserId];
    final password = values[_kPassword];

    if (refreshToken == null ||
        issuedAtRaw == null ||
        userId == null ||
        password == null) {
      return null;
    }

    final issuedAt = DateTime.tryParse(issuedAtRaw);
    if (issuedAt == null) return null;

    return _cached = StoredSession(
      refreshToken: refreshToken,
      issuedAt: issuedAt,
      userId: userId,
      password: password,
      authToken: values[_kAuthToken],
      rawToken: values[_kRawToken],
      moduleId: values[_kModuleId] == null
          ? null
          : int.tryParse(values[_kModuleId]!),
      moduleRoleId: values[_kModuleRoleId] == null
          ? null
          : int.tryParse(values[_kModuleRoleId]!),
    );
  }

  Future<void> save(StoredSession session) async {
    _cached = session;
    await Future.wait([
      _storage.write(key: _kToken, value: session.refreshToken),
      _storage.write(
        key: _kIssuedAt,
        value: session.issuedAt.toIso8601String(),
      ),
      _storage.write(key: _kUserId, value: session.userId),
      _storage.write(key: _kPassword, value: session.password),
      if (session.authToken != null)
        _storage.write(key: _kAuthToken, value: session.authToken!),
      if (session.rawToken != null)
        _storage.write(key: _kRawToken, value: session.rawToken!),
      if (session.moduleId != null)
        _storage.write(key: _kModuleId, value: '${session.moduleId}'),
      if (session.moduleRoleId != null)
        _storage.write(
          key: _kModuleRoleId,
          value: '${session.moduleRoleId}',
        ),
    ]);
  }

  /// Clears the session only.
  ///
  /// Deliberately does not touch the local database: queued collections are the
  /// officer's record of cash they physically hold, and must survive a logout.
  Future<void> clear() async {
    _cached = null;
    await Future.wait([
      _storage.delete(key: _kToken),
      _storage.delete(key: _kIssuedAt),
      _storage.delete(key: _kUserId),
      _storage.delete(key: _kPassword),
      _storage.delete(key: _kAuthToken),
      _storage.delete(key: _kRawToken),
      _storage.delete(key: _kModuleId),
      _storage.delete(key: _kModuleRoleId),
    ]);
  }
}
