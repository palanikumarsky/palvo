import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:palvo/core/config/api_config.dart';
import 'package:palvo/core/network/auth_interceptor.dart';

/// Builds the app's single [Dio] instance. Create it once in `main` and pass
/// it to the repositories that need it.
class DioClient {
  /// With [auth], every request carries the access token and refreshes it
  /// on 401.
  static Dio create({AuthInterceptor? auth}) {
    final dio = Dio(
      BaseOptions(
        // Dio rejects a relative base URL, which is all [ApiConfig.apiUrl] is
        // when API_BASE_URL wasn't passed (e.g. running on mocks).
        baseUrl: ApiConfig.isConfigured ? ApiConfig.apiUrl : '',
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        contentType: Headers.jsonContentType,
      ),
    );

    if (auth != null) dio.interceptors.add(auth);

    if (kDebugMode) {
      // Method, URL and status only. Bodies hold the password and tokens, and
      // headers will hold the Authorization token.
      dio.interceptors.add(
        LogInterceptor(
          request: true,
          requestHeader: false,
          requestBody: false,
          responseHeader: false,
          responseBody: false,
          logPrint: (line) => debugPrint(line.toString()),
        ),
      );
    }

    return dio;
  }

  /// Fire-and-forget request so a sleeping server starts booting while the
  /// user is still on the splash and sign-in screens. Failures are ignored.
  static void wakeServer(Dio dio) {
    if (!ApiConfig.isConfigured) return;
    dio.get<void>(ApiConfig.healthUrl).ignore();
  }
}
