/// Backend settings passed at build time, e.g.
/// `flutter run --dart-define=API_BASE_URL=https://palvo-api.onrender.com`.
///
/// [baseUrl] is the server root; the versioned API lives under [apiUrl].
class ApiConfig {
  static const String baseUrl = String.fromEnvironment('API_BASE_URL');

  static const String apiUrl = '$baseUrl/api/v1';

  /// Outside /api/v1. Hit on launch to wake the server.
  static const String healthUrl = '$baseUrl/health';

  // The server sleeps when idle on Render's free plan, and the first request
  // after that can take 30–60 s while it boots.
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 60);

  /// How long a request can run before the UI says the server is waking up.
  static const Duration slowRequestHint = Duration(seconds: 5);

  static bool get isConfigured => baseUrl.isNotEmpty;
}
