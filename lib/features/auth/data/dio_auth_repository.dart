import 'package:palvo/core/errors/auth_exception.dart';
import 'package:palvo/features/auth/data/auth_repository.dart';
import 'package:palvo/features/auth/models/user.dart';

/// Real backend implementation. Placeholder until the API exists.
///
/// TODO: add `dio`, inject a `Dio` client, call the auth endpoints and map
/// `DioException`s / error responses to [AuthException].
class DioAuthRepository implements AuthRepository {
  User? _currentUser;

  @override
  User? get currentUser => _currentUser;

  @override
  Future<User> signIn({required String email, required String password}) {
    throw const AuthException('Sign in is not available yet');
  }

  @override
  Future<User> signUp({
    required String name,
    required String email,
    required String password,
    required String setupCode,
  }) {
    throw const AuthException('Sign up is not available yet');
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
  }
}
