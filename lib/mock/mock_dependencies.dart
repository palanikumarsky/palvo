import 'package:palvo/core/di/app_dependencies.dart';
import 'package:palvo/core/di/session_dependencies.dart';
import 'package:palvo/features/auth/data/auth_repository.dart';
import 'package:palvo/features/auth/models/user.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/mock/repositories/mock_auth_repository.dart';
import 'package:palvo/mock/repositories/mock_spaces_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The fixtures in `lib/mock`, served by the mock repositories. Used when
/// running with mocks (see MockConfig) and in tests.
class MockDependencies implements AppDependencies {
  @override
  final AuthRepository authRepository;

  @override
  final SharedPreferences? prefs;

  /// Builds each session's repository.
  final SpacesRepository Function() _spaces;

  MockDependencies({
    AuthRepository? authRepository,
    this.prefs,
    SpacesRepository Function()? spaces,
  }) : authRepository = authRepository ?? MockAuthRepository(),
       _spaces = spaces ?? MockSpacesRepository.new;

  /// For running the app on mocks: the theme is still saved.
  static Future<MockDependencies> create() async =>
      MockDependencies(prefs: await SharedPreferences.getInstance());

  @override
  void wakeServer() {}

  @override
  SessionDependencies startSession(User user) =>
      SessionDependencies(user: user, spaces: _spaces());
}
