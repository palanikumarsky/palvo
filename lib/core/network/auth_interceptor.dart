import 'dart:async';

import 'package:dio/dio.dart';
import 'package:palvo/core/config/api_config.dart';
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

  /// Where [refreshSession] sends the refresh. Retries after a 401 use the
  /// failed request's own base URL.
  final String _baseUrl;

  final _sessionExpired = StreamController<void>.broadcast();

  /// The refresh in flight, shared by every caller (REST and the realtime
  /// socket) so the rotating refresh token is only used once.
  Future<AuthTokens>? _refreshing;

  AuthInterceptor(this._tokenStorage, {Dio? plainDio, String? baseUrl})
    : _plainDio = plainDio ?? Dio(),
      _baseUrl = baseUrl ?? ApiConfig.apiUrl;

  /// Fires when the session can't be refreshed and the tokens were cleared.
  Stream<void> get sessionExpired => _sessionExpired.stream;

  /// The stored tokens, or null when signed out.
  Future<AuthTokens?> readTokens() => _tokenStorage.read();

  /// Refreshes the token pair outside a request (e.g. for the realtime
  /// socket). False when signed out, offline, or the session has ended.
  Future<bool> refreshSession() async {
    final tokens = await _tokenStorage.read();
    if (tokens == null) return false;
    try {
      await _refreshShared(
        RequestOptions(
          baseUrl: _baseUrl,
          connectTimeout: ApiConfig.connectTimeout,
          receiveTimeout: ApiConfig.receiveTimeout,
        ),
        tokens,
      );
      return true;
    } on DioException {
      return false;
    }
  }

  /// Ends the session as if the refresh had been rejected, e.g. when the
  /// server says this user's sessions were revoked.
  Future<void> endSession() async {
    await _tokenStorage.clear();
    _sessionExpired.add(null);
  }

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
        tokens = await _refreshShared(request, tokens);
      } on DioException catch (refreshError) {
        // Rejected, or signed out meanwhile: the session is over. Report the
        // 401.
        if (refreshError.response?.statusCode == 401 ||
            refreshError.message == _signedOut) {
          return handler.next(err);
        }
        // Offline, timed out or the server failed: the tokens are kept, and
        // the caller gets that failure rather than the 401, so it doesn't
        // take the session for over.
        return handler.next(_refreshFailed(request, refreshError));
      }
    }

    try {
      request.headers['Authorization'] = tokens.authorizationHeader;
      handler.resolve(await _plainDio.fetch<dynamic>(request));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  /// [refreshError] (a refresh that didn't go through), reported on the
  /// [request] that needed it. A 401 from the API then always means the
  /// session has ended.
  static DioException _refreshFailed(
    RequestOptions request,
    DioException refreshError,
  ) => DioException(
    requestOptions: request,
    response: refreshError.response,
    type: refreshError.type,
    error: refreshError.error,
    stackTrace: refreshError.stackTrace,
    message: refreshError.message,
  );

  /// Joins the refresh in flight, if any, rather than starting a second one
  /// with the same (by then used) refresh token.
  Future<AuthTokens> _refreshShared(RequestOptions base, AuthTokens tokens) =>
      _refreshing ??= _refresh(
        base,
        tokens,
      ).whenComplete(() => _refreshing = null);

  Future<AuthTokens> _refresh(RequestOptions base, AuthTokens tokens) async {
    final Response<Map<String, dynamic>> response;
    try {
      response = await _plainDio.fetch<Map<String, dynamic>>(
        base.copyWith(
          method: 'POST',
          path: '/auth/refresh',
          queryParameters: {},
          headers: {},
          data: {'refresh_token': tokens.refreshToken},
          responseType: ResponseType.json,
        ),
      );
    } on DioException catch (e) {
      // Refresh token expired or revoked: the session is over.
      if (e.response?.statusCode == 401) await endSession();
      rethrow;
    }
    final refreshed = AuthTokens.fromJson(response.data!);
    if (!await _tokenStorage.replace(tokens, refreshed)) {
      // Signed out (or in again) while this was in flight. Saving would bring
      // the old session back, so revoke the new refresh token instead, best
      // effort as in signOut.
      _plainDio
          .fetch<void>(
            base.copyWith(
              method: 'POST',
              path: '/auth/logout',
              queryParameters: {},
              headers: {},
              data: {'refresh_token': refreshed.refreshToken},
            ),
          )
          .ignore();
      throw DioException(
        requestOptions: base,
        type: DioExceptionType.cancel,
        message: _signedOut,
      );
    }
    return refreshed;
  }

  /// Why a refresh that finished after signing out was dropped.
  static const String _signedOut = 'Signed out while the token was refreshed';
}
