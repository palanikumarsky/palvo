import 'package:palvo/core/di/session_dependencies.dart';
import 'package:palvo/features/auth/data/auth_repository.dart';
import 'package:palvo/features/auth/models/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Everything the app needs for its whole lifetime, built once in `main`.
///
/// This is the only place that decides between the real API and the mocks:
/// see LiveDependencies and MockDependencies. Widgets read it with
/// `context.read<AppDependencies>()`; tests pass their own to PalvoApp.
abstract class AppDependencies {
  AuthRepository get authRepository;

  /// Where app settings like the theme are saved. Null when they aren't
  /// kept (tests).
  SharedPreferences? get prefs;

  /// Starts a sleeping server booting while the splash and sign-in screens
  /// are up, so the first real request doesn't take the full cold start.
  void wakeServer();

  /// Builds what only exists while [user] is signed in. The caller disposes
  /// it on sign-out.
  SessionDependencies startSession(User user);
}
