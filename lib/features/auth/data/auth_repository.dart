import 'package:palvo/features/auth/models/auth_session.dart';
import 'package:palvo/features/auth/models/user.dart';

/// Contract for authentication. Screens and blocs depend only on this, so the
/// mock and real (dio) implementations can be swapped freely.
///
/// Implementations throw [AuthException] for expected failures.
abstract class AuthRepository {
  /// The user for the saved session, or `null` when there is none or the
  /// server no longer accepts it.
  Future<User?> restoreSession();

  Future<AuthSession> signIn({required String email, required String password});

  Future<AuthSession> signUp({
    required String name,
    required String email,
    required String password,
    required String setupCode,
  });

  Future<void> signOut();

  /// Fires when the server ends the session (the refresh token stopped
  /// working), so the app can go back to sign-in.
  Stream<void> get sessionExpired;
}
