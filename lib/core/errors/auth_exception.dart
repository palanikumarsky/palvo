/// Thrown by an [AuthRepository] when an auth operation fails for a reason
/// that is safe to show to the user (e.g. wrong credentials, used code).
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}
