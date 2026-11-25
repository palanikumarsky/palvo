@Tags(['unit'])
library;

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:palvo/core/errors/auth_exception.dart';

DioException _response(
  int status,
  Object? data, {
  Map<String, List<String>> headers = const {},
}) {
  final options = RequestOptions(path: '/auth/login');
  return DioException.badResponse(
    statusCode: status,
    requestOptions: options,
    response: Response(
      requestOptions: options,
      statusCode: status,
      data: data,
      headers: Headers.fromMap(headers),
    ),
  );
}

Map<String, dynamic> _error(String code) => {
  'error': {'code': code, 'message': 'server text, never shown'},
};

void main() {
  test('maps API error codes, ignoring the server message', () {
    final cases = {
      'account_not_found': (401, 'No account uses this email.'),
      'invalid_credentials': (401, 'Wrong password. Check it and try again.'),
      'access_removed': (
        403,
        'Your access to Palvo was removed. Contact an admin.',
      ),
      'validation_error': (422, 'Check your email and password.'),
      'internal_error': (500, 'Something went wrong. Try again.'),
    };
    cases.forEach((code, expected) {
      final e = AuthException.fromDio(_response(expected.$1, _error(code)));
      expect(e.code, code);
      expect(e.message, expected.$2);
    });
  });

  test('rate_limited reads Retry-After', () {
    final e = AuthException.fromDio(
      _response(
        429,
        _error('rate_limited'),
        headers: {
          'retry-after': ['42'],
        },
      ),
    );
    expect(e.code, AuthException.rateLimited);
    expect(e.retryAfter, const Duration(seconds: 42));
    expect(e.message, 'Too many attempts. Try again in 42 seconds.');
  });

  test('connection problems map to network', () {
    final options = RequestOptions(path: '/auth/login');
    for (final e in [
      DioException.connectionTimeout(
        timeout: Duration.zero,
        requestOptions: options,
      ),
      DioException.connectionError(requestOptions: options, reason: 'offline'),
    ]) {
      expect(
        AuthException.fromDio(e).message,
        'Can’t reach Palvo. Check your connection.',
      );
    }
  });

  test('a body without an error code is unknown', () {
    final e = AuthException.fromDio(_response(502, '<html>Bad gateway</html>'));
    expect(e.code, AuthException.unknown);
  });
}
