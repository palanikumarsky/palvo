import 'dart:async';

import 'package:dio/dio.dart';
import 'package:palvo/core/storage/token_storage.dart';
import 'package:palvo/features/auth/models/auth_tokens.dart';

/// Attaches the access token to every request and, when the API answers 401,
/// refreshes the token pair once and retries.
///
/// Queued, so concurrent 401s refresh only once: the refresh token rotates
/// on every use, and a second refresh with the old one would fail.
class AuthInterceptor extends QueuedInterceptor {
  /// Set `extra: {AuthInterceptor.skipAuth: true}` on requests that must not
  /// carry or refresh a token (login, signup, refresh, logout).
  static const String skipAuth = 'skipAuth';

  final TokenStorage _tokenStorage;

  /// Sends the refresh and the retry. Has no interceptors, so a 401 there
  /// can't loop back into this one.
  final Dio _plainDio;

  final _sessionExpired = StreamController<void>.broadcast();

  AuthInterceptor(this._tokenStorage, {Dio? plainDio})
    : _plainDio = plainDio ?? Dio();

  /// Fires when the session can't be refreshed and the tokens were cleared.
  Stream<void> get sessionExpired => _sessionExpired.stream;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[skipAuth] != true) {
      final tokens = await _tokenStorage.read();
      if (tokens != null) {
        options.headers['Authorization'] = tokens.authorizationHeader;
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final sentAuth = request.headers['Authorization'];
    if (err.response?.statusCode != 401 ||
        request.extra[skipAuth] == true ||
        sentAuth == null) {
      return handler.next(err);
    }

    var tokens = await _tokenStorage.read();
    if (tokens == null) return handler.next(err);

    // Another request may have refreshed while this one waited in the queue.
    if (tokens.authorizationHeader == sentAuth) {
      try {
        tokens = await _refresh(request, tokens);
      } on DioException catch (e) {
        if (e.response?.statusCode == 401) {
          // Refresh token expired or revoked: the session is over.
          await _tokenStorage.clear();
          _sessionExpired.add(null);
        }
        // Offline or the server failed: keep the tokens, report the 401.
        return handler.next(err);
      }
    }

    try {
      request.headers['Authorization'] = tokens.authorizationHeader;
      handler.resolve(await _plainDio.fetch<dynamic>(request));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  Future<AuthTokens> _refresh(RequestOptions failed, AuthTokens tokens) async {
    final response = await _plainDio.fetch<Map<String, dynamic>>(
      failed.copyWith(
        method: 'POST',
        path: '/auth/refresh',
        queryParameters: {},
        headers: {},
        data: {'refresh_token': tokens.refreshToken},
        responseType: ResponseType.json,
      ),
    );
    final refreshed = AuthTokens.fromJson(response.data!);
    await _tokenStorage.save(refreshed);
    return refreshed;
  }
}
