import 'token_store.dart';

/// Renews an expiring session without involving the user.
///
/// Implemented in the authentication feature (which owns the login call) and
/// consumed by [AuthInterceptor] here in core, so the network layer can refresh
/// a token without depending on the feature directly.
abstract interface class SessionRenewer {
  /// Logs in again with the stored credentials, returning the new session or
  /// null if the server refused (password changed, account disabled).
  Future<StoredSession?> renew(StoredSession expired);

  /// Called when renewal fails and the app must return to the login screen.
  /// Queued work is preserved; only the session is dropped.
  ///
  /// Named to avoid colliding with `AuthRepository.onSessionLost`, which is the
  /// stream the router listens to — the same class implements both interfaces.
  Future<void> handleSessionLost();
}
