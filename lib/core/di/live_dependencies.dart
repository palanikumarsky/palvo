import 'package:dio/dio.dart';
import 'package:palvo/core/config/api_config.dart';
import 'package:palvo/core/di/app_dependencies.dart';
import 'package:palvo/core/di/session_dependencies.dart';
import 'package:palvo/core/network/auth_interceptor.dart';
import 'package:palvo/core/network/dio_client.dart';
import 'package:palvo/core/realtime/realtime_connection.dart';
import 'package:palvo/core/storage/token_storage.dart';
import 'package:palvo/features/auth/data/auth_repository.dart';
import 'package:palvo/features/auth/data/dio_auth_repository.dart';
import 'package:palvo/features/auth/models/user.dart';
import 'package:palvo/features/profile/data/dio_spaces_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The real API.
class LiveDependencies implements AppDependencies {
  final Dio _dio;

  /// The token handling behind [_dio], shared with the realtime connection.
  final AuthInterceptor _auth;

  @override
  final AuthRepository authRepository;

  @override
  final SharedPreferences prefs;

  LiveDependencies._(this._dio, this._auth, this.authRepository, this.prefs);

  static Future<LiveDependencies> create() async {
    final tokenStorage = TokenStorage();
    // Before anything reads the tokens, so a reinstall starts signed out.
    await tokenStorage.clearIfFreshInstall();

    // Loaded before the first frame so the saved theme shows from the start.
    final prefs = await SharedPreferences.getInstance();

    final auth = AuthInterceptor(tokenStorage);
    final dio = DioClient.create(auth: auth);
    return LiveDependencies._(
      dio,
      auth,
      DioAuthRepository(dio, tokenStorage, sessionExpired: auth.sessionExpired),
      prefs,
    );
  }

  @override
  void wakeServer() => DioClient.wakeServer(_dio);

  @override
  SessionDependencies startSession(User user) {
    final realtime = ApiConfig.isConfigured
        ? SocketIoConnection(
            readTokens: _auth.readTokens,
            refreshSession: _auth.refreshSession,
            endSession: _auth.endSession,
          )
        : null;
    return SessionDependencies(
      user: user,
      spaces: DioSpacesRepository(
        _dio,
        currentUserId: user.id,
        realtime: realtime,
      ),
      realtime: realtime,
    );
  }
}
