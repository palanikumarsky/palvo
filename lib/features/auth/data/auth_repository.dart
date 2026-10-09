import 'package:palvo/features/auth/models/user.dart';

/// Contract for authentication. Screens and blocs depend only on this, so the
/// fake and real (dio) implementations can be swapped freely.
///
/// Implementations throw [AuthException] for expected failures.
abstract class AuthRepository {
  /// The signed-in user, or `null` when signed out.
  User? get currentUser;

  Future<User> signIn({required String email, required String password});

  Future<User> signUp({
    required String name,
    required String email,
    required String password,
    required String setupCode,
  });

  Future<void> signOut();
}
