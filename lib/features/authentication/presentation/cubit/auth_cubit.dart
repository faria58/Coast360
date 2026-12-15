import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/resources/failure.dart';
import '../../domain/entities/officer.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/login_usecase.dart';

part 'auth_cubit.freezed.dart';

@freezed
sealed class AuthState with _$AuthState {
  /// Before the stored session has been checked. The splash screen shows here.
  const factory AuthState.unknown() = AuthUnknown;

  const factory AuthState.signedOut({
    /// Set when the session ended involuntarily, so the login screen can
    /// explain why rather than just appearing.
    String? reason,
  }) = AuthSignedOut;

  const factory AuthState.authenticating() = AuthAuthenticating;

  const factory AuthState.signedIn({required Officer officer}) = AuthSignedIn;

  const factory AuthState.failed({required Failure failure}) = AuthFailed;
}

/// Owns the session for the whole app.
///
/// Registered as a singleton because the router listens to it: a session lost
/// mid-route has to redirect from wherever the officer happens to be.
@lazySingleton
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._login, this._repository) : super(const AuthState.unknown()) {
    _sessionLostSubscription = _repository.onSessionLost.listen((_) {
      emit(const AuthState.signedOut(reason: 'sessionExpired'));
    });
  }

  final LoginUsecase _login;
  final AuthRepository _repository;

  late final StreamSubscription<void> _sessionLostSubscription;

  /// Called once at startup.
  Future<void> restore() async {
    final officer = await _repository.restoreSession();
    emit(
      officer == null
          ? const AuthState.signedOut()
          : AuthState.signedIn(officer: officer),
    );
  }

  Future<void> signIn({
    required String userId,
    required String password,
  }) async {
    emit(const AuthState.authenticating());

    final result = await _login(
      LoginParams(userId: userId.trim(), password: password),
    );

    emit(
      result.match(
        (failure) => AuthState.failed(failure: failure),
        (officer) => AuthState.signedIn(officer: officer),
      ),
    );
  }

  Future<void> signOut() async {
    await _repository.logout();
    emit(const AuthState.signedOut());
  }

  Officer? get officer => switch (state) {
    AuthSignedIn(:final officer) => officer,
    _ => null,
  };

  @override
  Future<void> close() {
    _sessionLostSubscription.cancel();
    return super.close();
  }
}
