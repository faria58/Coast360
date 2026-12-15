import 'dart:async';
import 'dart:convert';

import 'package:fpdart/fpdart.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/network/session_renewer.dart';
import '../../../../core/network/token_store.dart';
import '../../../../core/resources/failure.dart';
import '../../../../core/services/working_date_service.dart';
import '../../domain/entities/module_access.dart';
import '../../domain/entities/officer.dart';
import '../../domain/repositories/auth_repository.dart';
import '../data_sources/remote/auth_remote_data_source.dart';
import '../models/login_response_model.dart';

/// Implements both the app-facing [AuthRepository] and the network layer's
/// [SessionRenewer].
///
/// One class serves both because they are the same operation seen from two
/// sides: the UI calls `login` explicitly, and the interceptor calls `renew`
/// implicitly with stored credentials. Splitting them would mean two paths that
/// have to stay in agreement about how a session is persisted.
///
/// Both interfaces are bound to this single instance in `AuthModule` rather
/// than with `@LazySingleton(as:)` here — injectable honours only one `as:`
/// binding per class, and two annotations would silently leave one interface
/// unregistered.
class AuthRepositoryImpl implements AuthRepository, SessionRenewer {
  AuthRepositoryImpl(
    this._remote,
    this._tokenStore,
    this._preferences,
    this._workingDate,
    this._database,
  );

  final AuthRemoteDataSource _remote;
  final TokenStore _tokenStore;
  final SharedPreferences _preferences;
  final WorkingDateService _workingDate;
  final AppDatabase _database;

  final StreamController<void> _sessionLost =
      StreamController<void>.broadcast();

  static const _kOfficer = 'officer_profile';

  @override
  Stream<void> get onSessionLost => _sessionLost.stream;

  @override
  Future<Either<Failure, Officer>> login({
    required String userId,
    required String password,
  }) async {
    final result = await _remote.login(userId: userId, password: password);

    final failure = result.getLeft().toNullable();
    if (failure != null) return left(failure);

    final response = result.getRight().toNullable()!;

    if (response.sessionToken.isEmpty) {
      return left(
        Failure(
          message: 'The server did not return a session token.',
          kind: FailureKind.server,
        ),
      );
    }

    final officer = _toOfficer(response);
    if (officer == null) {
      return left(
        Failure(
          message: 'The server did not return your profile.',
          kind: FailureKind.server,
        ),
      );
    }

    // A different officer on this device gets a clean slate, whether or not
    // the previous one signed out properly — an app killed mid-session, or a
    // handset passed between staff, would otherwise leave one officer looking
    // at another branch's members and collections.
    final previous = _readCachedOfficer();
    if (previous != null && previous.userId != officer.userId) {
      await _database.clearAllData();
    }

    final session = await _resolveSession(
      response: response,
      userId: userId,
      password: password,
    );
    await _persist(session: session.session, officer: officer);

    // The system's operative date is whatever the backend reports as its
    // transaction date — not the device clock. A session that starts on a new
    // day should not inherit yesterday's working date, so the sign-in sets the
    // working date from the token refresh (see `_scopedToken`).
    final backendDate = session.transactionDate;
    if (backendDate != null) {
      await _workingDate.set(backendDate);
    }

    return right(officer);
  }

  @override
  Future<Officer?> restoreSession() async {
    final session = await _tokenStore.read();
    if (session == null) return null;

    final cached = _readCachedOfficer();
    if (cached == null) return null;

    // An expired token is not a reason to bounce the officer to login — the
    // interceptor renews silently on the next request. Only a missing session
    // sends them back.
    //
    // A cold start is still a fresh session, so the backend's transaction date
    // is adopted in the background (never blocking splash on the network). The
    // stored working date stands until the refresh lands — an officer without
    // connectivity keeps their offline date.
    unawaited(_refreshSession(session, adoptWorkingDate: true));
    return cached;
  }

  @override
  Future<void> logout() async {
    await _tokenStore.clear();
    await _preferences.remove(_kOfficer);
    // Everything local goes: the synced tables carry a branch's member names,
    // phone numbers, addresses and balances, and none of that should outlive
    // the session on a handset that may be shared or handed on.
    await _database.clearAllData();
  }

  // --- SessionRenewer ----------------------------------------------------

  @override
  Future<StoredSession?> renew(StoredSession expired) =>
      _refreshSession(expired, adoptWorkingDate: false);

  /// Re-authenticates with the stored credentials and re-scopes the session.
  ///
  /// The interceptor's silent renewal ([renew]) must not recompute the working
  /// date — an officer's deliberately backdated date survives a mid-shift
  /// token expiry. A cold start, by contrast, is a new session: its refresh
  /// ([adoptWorkingDate]) adopts the backend transaction date just like a
  /// fresh sign-in, so the admission date is the system's, not the device's.
  Future<StoredSession?> _refreshSession(
    StoredSession expired, {
    required bool adoptWorkingDate,
  }) async {
    final result = await _remote.login(
      userId: expired.userId,
      password: expired.password,
    );

    return result.match((failure) => null, (response) async {
      if (response.sessionToken.isEmpty) return null;
      final resolved = await _resolveSession(
        response: response,
        userId: expired.userId,
        password: expired.password,
        moduleId: expired.moduleId,
        moduleRoleId: expired.moduleRoleId,
      );
      final renewed = resolved.session;
      if (adoptWorkingDate) {
        final backendDate = resolved.transactionDate;
        if (backendDate != null) {
          await _workingDate.set(backendDate);
        }
      }
      unawaited(_tokenStore.save(renewed));
      return renewed;
    });
  }

  // --- Module session ----------------------------------------------------

  /// Builds the session that survives in [TokenStore].
  ///
  /// Uses the sign-in token directly without calling
  /// RefreshTokenWithModuleMenu. The new sign-in API returns only `authToken`;
  /// older responses fall back to `refreshToken` via [sessionToken].
  Future<({StoredSession session, DateTime? transactionDate})> _resolveSession({
    required LoginResponseModel response,
    required String userId,
    required String password,
    int? moduleId,
    int? moduleRoleId,
  }) async {
    var scope = (moduleId: moduleId, roleId: moduleRoleId);
    if (scope.moduleId == null || scope.roleId == null) {
      scope = _defaultModuleScope(response.modules) ?? scope;
    }

    final token = response.sessionToken;

    return (
      session: StoredSession(
        // Both bearer slots carry the same token: memberClient (port 800,
        // uses `token`) and dataClient (port 802, uses `rawToken`) read
        // different fields. The old API issued distinct tokens per port; the
        // new sign-in returns a single authToken for both.
        refreshToken: token,
        issuedAt: DateTime.now(),
        userId: userId,
        password: password,
        authToken: response.authToken.isNotEmpty ? response.authToken : null,
        rawToken: token,
        moduleId: scope.moduleId,
        moduleRoleId: scope.roleId,
      ),
      transactionDate: null,
    );
  }

  /// The web mints a token per module + role. This app is a field client, so
  /// it uses the Micro Finance module (4) when the officer has it, otherwise
  /// whatever module has an actionable role.
  ({int moduleId, int roleId})? _defaultModuleScope(
    List<ModuleModel> modules,
  ) {
    ({int moduleId, int roleId})? fallback;
    for (final module in modules) {
      final id = module.moduleId;
      if (id == null || module.roleIds.isEmpty) continue;
      final candidate = (moduleId: id, roleId: module.roleIds.first);
      if (id == 4) return candidate;
      fallback ??= candidate;
    }
    return fallback;
  }

  @override
  Future<void> handleSessionLost() async {
    await logout();
    if (!_sessionLost.isClosed) _sessionLost.add(null);
  }

  // --- Persistence -------------------------------------------------------

  Future<void> _persist({
    required StoredSession session,
    required Officer officer,
  }) async {
    await _tokenStore.save(session);
    await _preferences.setString(_kOfficer, _encodeOfficer(officer));
  }

  Officer? _toOfficer(LoginResponseModel response) {
    final personal = response.personal;
    if (personal == null) return null;

    return Officer(
      userId: personal.userId ?? 0,
      employeeId: personal.employeeId ?? 0,
      name: personal.empName ?? '',
      officeId: personal.officeId ?? 0,
      officeName: personal.officeName ?? '',
      designation: personal.designation,
      department: personal.department,
      email: personal.email,
      imageUrl: personal.imageUrl,
      isPrivileged: response.isPrivilegedUser,
      modules: response.modules
          .where((m) => m.moduleId != null)
          .map(
            (m) => OfficerModule(
              moduleId: m.moduleId!,
              name: m.moduleName ?? '',
              title: m.title ?? '',
              url: m.url ?? '',
              roleIds: m.roleIds,
              displayOrder: m.displayOrder ?? 0,
              iconClass: m.iconClass,
              colorClass: m.colorClass,
            ),
          )
          .toList(),
    );
  }

  // The profile is small and non-secret, so it lives in SharedPreferences
  // rather than encrypted storage — which keeps splash-screen startup off the
  // slower keystore-backed path.
  String _encodeOfficer(Officer officer) => jsonEncode({
    'userId': officer.userId,
    'employeeId': officer.employeeId,
    'name': officer.name,
    'officeId': officer.officeId,
    'officeName': officer.officeName,
    'designation': officer.designation,
    'department': officer.department,
    'email': officer.email,
    'imageUrl': officer.imageUrl,
    'isPrivileged': officer.isPrivileged,
    'modules': [
      for (final module in officer.modules)
        {
          'moduleId': module.moduleId,
          'name': module.name,
          'title': module.title,
          'url': module.url,
          'roleIds': module.roleIds,
          'displayOrder': module.displayOrder,
          'iconClass': module.iconClass,
          'colorClass': module.colorClass,
        },
    ],
  });

  Officer? _readCachedOfficer() {
    final raw = _preferences.getString(_kOfficer);
    if (raw == null) return null;

    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return Officer(
        userId: json['userId'] as int? ?? 0,
        employeeId: json['employeeId'] as int? ?? 0,
        name: json['name'] as String? ?? '',
        officeId: json['officeId'] as int? ?? 0,
        officeName: json['officeName'] as String? ?? '',
        designation: json['designation'] as String?,
        department: json['department'] as String?,
        email: json['email'] as String?,
        imageUrl: json['imageUrl'] as String?,
        isPrivileged: json['isPrivileged'] as bool? ?? false,
        modules: [
          for (final raw
              in (json['modules'] as List<dynamic>? ?? const <dynamic>[]))
            if (raw is Map<String, dynamic>)
              OfficerModule(
                moduleId: raw['moduleId'] as int? ?? 0,
                name: raw['name'] as String? ?? '',
                title: raw['title'] as String? ?? '',
                url: raw['url'] as String? ?? '',
                roleIds: (raw['roleIds'] as List<dynamic>? ?? const <dynamic>[])
                    .whereType<int>()
                    .toList(),
                displayOrder: raw['displayOrder'] as int? ?? 0,
                iconClass: raw['iconClass'] as String?,
                colorClass: raw['colorClass'] as String?,
              ),
        ],
      );
    } catch (_) {
      // A profile written by an older build is not worth crashing over; the
      // officer just signs in again.
      return null;
    }
  }
}
