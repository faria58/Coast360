import 'package:fpdart/fpdart.dart';

import '../../../../core/resources/failure.dart';
import '../entities/officer.dart';

abstract interface class AuthRepository {
  /// Authenticates and persists the session.
  Future<Either<Failure, Officer>> login({
    required String userId,
    required String password,
  });

  /// Returns the stored officer if a usable session exists, or null.
  ///
  /// Used by the splash screen to decide whether to go straight to the
  /// dashboard.
  Future<Officer?> restoreSession();

  /// Drops the session. Queued offline work is deliberately left intact.
  Future<void> logout();

  /// Emits when the session is lost involuntarily (renewal failed), so the
  /// router can send the officer back to the login screen.
  Stream<void> get onSessionLost;
}
