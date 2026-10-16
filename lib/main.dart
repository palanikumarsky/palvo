import 'package:flutter/material.dart';
import 'package:palvo/core/network/auth_interceptor.dart';
import 'package:palvo/core/network/dio_client.dart';
import 'package:palvo/core/storage/token_storage.dart';
import 'package:palvo/features/auth/data/auth_repository.dart';
import 'package:palvo/features/auth/data/dio_auth_repository.dart';
import 'package:palvo/mock/mock_config.dart';
import 'package:palvo/mock/repositories/mock_auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final tokenStorage = TokenStorage();
  // Before anything reads the tokens, so a reinstall starts signed out.
  await tokenStorage.clearIfFreshInstall();

  // Loaded before the first frame so the saved theme shows from the start.
  final prefs = await SharedPreferences.getInstance();

  final auth = AuthInterceptor(tokenStorage);
  final dio = DioClient.create(auth: auth);

  final AuthRepository authRepository = MockConfig.enabled
      ? MockAuthRepository()
      : DioAuthRepository(
          dio,
          tokenStorage,
          sessionExpired: auth.sessionExpired,
        );

  runApp(
    PalvoApp(
      dio: dio,
      auth: auth,
      authRepository: authRepository,
      prefs: prefs,
    ),
  );
}
