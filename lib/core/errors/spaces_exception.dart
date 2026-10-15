import 'package:dio/dio.dart';

/// Thrown by a [SpacesRepository] when a call fails for a reason that is
/// safe to show to the user.
class SpacesException implements Exception {
  final String message;

  /// The API's error code, e.g. `channel_name_taken`, when there is one.
  /// Branch on this, not on [message].
  final String? code;

  const SpacesException(this.message, {this.code});

  /// The one place a [DioException] from a spaces call becomes a
  /// [SpacesException].
  ///
  /// Unlike sign-in, which maps every code to its own text, this shows the
  /// API's message: it's written for people ("#general can't be renamed"),
  /// and there are too many codes to keep in step by hand.
  factory SpacesException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.connectionError:
        return const SpacesException(
          'Can’t reach Palvo. Check your connection.',
          code: 'network',
        );
      case DioExceptionType.badResponse:
        final error = _errorOf(e.response?.data);
        final code = error?['code'] as String?;
        final message = error?['message'] as String?;
        return switch (code) {
          null => const SpacesException(_generic),
          'validation_error' => const SpacesException(
            'Check what you entered and try again.',
            code: 'validation_error',
          ),
          'unauthorized' ||
          'invalid_token' ||
          'not_authenticated' => const SpacesException(
            'Your session ended. Sign in again.',
            code: 'unauthorized',
          ),
          _ => SpacesException(message ?? _generic, code: code),
        };
      default:
        return const SpacesException(_generic);
    }
  }

  static const String _generic = 'Something went wrong. Try again.';

  static Map<String, dynamic>? _errorOf(Object? data) {
    if (data is Map && data['error'] is Map) {
      return (data['error'] as Map).cast<String, dynamic>();
    }
    return null;
  }

  @override
  String toString() => message;
}
