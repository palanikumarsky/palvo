import 'package:dio/dio.dart';
import 'package:palvo/core/errors/auth_exception.dart';
import 'package:palvo/core/network/auth_interceptor.dart';
import 'package:palvo/core/storage/token_storage.dart';
import 'package:palvo/features/auth/data/auth_repository.dart';
import 'package:palvo/features/auth/models/auth_session.dart';
import 'package:palvo/features/auth/models/user.dart';

/// Real backend implementation, against `/api/v1`. The [AuthInterceptor] on
/// [_dio] attaches the access token and refreshes it.
class DioAuthRepository implements AuthRepository {
  final Dio _dio;
  final TokenStorage _tokenStorage;

  @override
  final Stream<void> sessionExpired;

  DioAuthRepository(
    this._dio,
    this._tokenStorage, {
    this.sessionExpired = const Stream.empty(),
  });

  /// For requests that must not carry or refresh the access token.
  static final _noAuth = Options(extra: {AuthInterceptor.skipAuth: true});

  @override
  Future<User?> restoreSession() async {
    final tokens = await _tokenStorage.read();
    if (tokens == null) return null;

    try {
      // The access token is usually expired by the next launch; the
      // interceptor refreshes it.
      final response = await _dio.get<Map<String, dynamic>>('/me');
      return User.fromJson(response.data!);
    } on DioException catch (e) {
      // 401 here means the refresh was rejected: sign in again. Other
      // failures (offline, cold start, a refresh that didn't go through)
      // keep the tokens.
      if (e.response?.statusCode == 401) {
        await _tokenStorage.clear();
        return null;
      }
      throw AuthException.fromDio(e);
    }
  }

  @override
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) {
    // The password is sent exactly as typed.
    return _authenticate('/auth/login', {
      'email': email.trim(),
      'password': password,
    });
  }

  @override
  Future<AuthSession> signUp({
    required String name,
    required String email,
    required String password,
    required String setupCode,
  }) {
    return _authenticate('/auth/signup', {
      'name': name,
      'email': email.trim(),
      'password': password,
      'setup_code': setupCode,
    });
  }

  /// Login and signup both return `{user, tokens}`.
  Future<AuthSession> _authenticate(
    String path,
    Map<String, dynamic> body,
  ) async {
    final Response<Map<String, dynamic>> response;
    try {
      response = await _dio.post<Map<String, dynamic>>(
        path,
        data: body,
        options: _noAuth,
      );
    } on DioException catch (e) {
      throw AuthException.fromDio(e);
    }

    final session = AuthSession.fromJson(response.data!);
    await _tokenStorage.save(session.tokens);
    return session;
  }

  @override
  Future<void> signOut() async {
    final tokens = await _tokenStorage.read();
    await _tokenStorage.clear();
    if (tokens == null) return;
    // Revoke the refresh token server-side. Best effort: signing out locally
    // must not wait on, or fail because of, the network.
    _dio
        .post<void>(
          '/auth/logout',
          data: {'refresh_token': tokens.refreshToken},
          options: _noAuth,
        )
        .ignore();
  }
}
