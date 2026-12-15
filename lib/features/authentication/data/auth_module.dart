import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/database/app_database.dart';
import '../../../core/network/session_renewer.dart';
import '../../../core/network/token_store.dart';
import '../../../core/services/working_date_service.dart';
import '../domain/repositories/auth_repository.dart';
import 'data_sources/remote/auth_remote_data_source.dart';
import 'repositories/auth_repository_impl.dart';

/// Binds [AuthRepositoryImpl] to both interfaces it implements.
///
/// The session and the credentials used to renew it must live in exactly one
/// place, so `AuthRepository` (what the UI calls) and `SessionRenewer` (what the
/// interceptor calls) resolve to the *same* instance. Two separate
/// registrations would give the interceptor its own copy, and a token renewed
/// on one would be invisible to the other.
@module
abstract class AuthModule {
  @lazySingleton
  AuthRepositoryImpl authRepositoryImpl(
    AuthRemoteDataSource remote,
    TokenStore tokenStore,
    SharedPreferences preferences,
    WorkingDateService workingDate,
    AppDatabase database,
  ) => AuthRepositoryImpl(
    remote,
    tokenStore,
    preferences,
    workingDate,
    database,
  );

  @lazySingleton
  AuthRepository authRepository(AuthRepositoryImpl impl) => impl;

  @lazySingleton
  SessionRenewer sessionRenewer(AuthRepositoryImpl impl) => impl;
}
