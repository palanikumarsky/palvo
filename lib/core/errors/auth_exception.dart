import 'package:dio/dio.dart';

/// Thrown by an [AuthRepository] when an auth operation fails.
///
/// Carries the API's machine-readable [code] (from
/// `{"error": {"code", "message"}}`). Branch on [code]; [message] is the text
/// we show, chosen here, never the server's message.
class AuthException implements Exception {
  // Codes sent by the API.
  static const String accountNotFound = 'account_not_found';
  static const String invalidCredentials = 'invalid_credentials';
  static const String accessRemoved = 'access_removed';
  static const String rateLimited = 'rate_limited';
  static const String validationError = 'validation_error';
  static const String emailTaken = 'email_taken';
  static const String signupNotAllowed = 'signup_not_allowed';

  // Client-side codes.
  static const String network = 'network';
  static const String unknown = 'unknown';

  final String code;

  /// From the `Retry-After` header on [rateLimited].
  final Duration? retryAfter;

  const AuthException(this.code, {this.retryAfter});

  /// The one place a [DioException] from an auth call becomes an
  /// [AuthException].
  factory AuthException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.connectionError:
        return const AuthException(network);
      case DioExceptionType.badResponse:
        final response = e.response!;
        final retryAfter = int.tryParse(
          response.headers.value('retry-after') ?? '',
        );
        return AuthException(
          _codeFrom(response.data) ?? unknown,
          retryAfter: retryAfter == null ? null : Duration(seconds: retryAfter),
        );
      default:
        return const AuthException(unknown);
    }
  }

  static String? _codeFrom(Object? data) {
    if (data is Map && data['error'] is Map) {
      final code = (data['error'] as Map)['code'];
      if (code is String) return code;
    }
    return null;
  }

  String get message => switch (code) {
    accountNotFound => 'No account uses this email.',
    invalidCredentials => 'Wrong password. Check it and try again.',
    accessRemoved => 'Your access to Palvo was removed. Contact an admin.',
    rateLimited => rateLimitedMessage(retryAfter),
    validationError => 'Check your email and password.',
    emailTaken => 'An account with this email already exists.',
    signupNotAllowed =>
      "The email or setup code doesn't match our records. Check both, or ask "
          'your inviter for a new code.',
    network => 'Can’t reach Palvo. Check your connection.',
    _ => 'Something went wrong. Try again.',
  };

  static String rateLimitedMessage(Duration? retryAfter) {
    if (retryAfter == null) return 'Too many attempts. Try again in a moment.';
    final seconds = retryAfter.inSeconds;
    return 'Too many attempts. Try again in $seconds '
        '${seconds == 1 ? 'second' : 'seconds'}.';
  }

  @override
  String toString() => 'AuthException($code)';
}
