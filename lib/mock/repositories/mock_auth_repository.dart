import 'package:palvo/core/errors/auth_exception.dart';
import 'package:palvo/features/auth/data/auth_repository.dart';
import 'package:palvo/features/auth/models/auth_session.dart';
import 'package:palvo/features/auth/models/auth_tokens.dart';
import 'package:palvo/features/auth/models/user.dart';
import 'package:palvo/mock/fixtures/users.dart';
import 'package:palvo/mock/mock_config.dart';

/// In-memory [AuthRepository] for building the UI before the backend exists.
///
/// NOTE: All data (users, used setup codes, session) lives in memory only and
/// resets every time the app restarts, so there's never a session to
/// restore. Every fixture user signs in with [mockPassword].
class MockAuthRepository implements AuthRepository {
  final MockScenario scenario;
  final Duration delay;

  MockAuthRepository({MockScenario? scenario, this.delay = MockConfig.delay})
    : scenario = scenario ?? MockConfig.scenario;

  final List<_MockAccount> _accounts = [
    for (final user in mockUsers())
      _MockAccount(user: user, password: mockPassword),
  ];

  /// Removed once used.
  final Set<String> _setupCodes = {...mockSetupCodes};

  late int _nextId = _accounts.length + 1;

  @override
  Future<User?> restoreSession() async => null;

  @override
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    await Future.delayed(delay);

    final error = scenario.signInError;
    if (error != null) {
      throw AuthException(
        error,
        retryAfter: error == AuthException.rateLimited
            ? const Duration(seconds: 10)
            : null,
      );
    }

    // Same codes as the API.
    final account = _findByEmail(email);
    if (account == null) {
      throw const AuthException(AuthException.accountNotFound);
    }
    if (account.password != password) {
      throw const AuthException(AuthException.invalidCredentials);
    }
    return _session(account.user);
  }

  @override
  Future<AuthSession> signUp({
    required String name,
    required String email,
    required String password,
    required String setupCode,
  }) async {
    await Future.delayed(delay);

    final error = scenario.signUpError;
    if (error != null) throw AuthException(error);

    final normalizedEmail = _normalizeEmail(email);
    if (_findByEmail(normalizedEmail) != null) {
      throw const AuthException(AuthException.emailTaken);
    }

    final code = setupCode.replaceAll('-', '').trim().toUpperCase();
    if (!_setupCodes.contains(code)) {
      throw const AuthException(AuthException.signupNotAllowed);
    }

    final user = User(
      id: 'u${_nextId++}',
      name: name.trim(),
      email: normalizedEmail,
      createdAt: DateTime.now(),
    );
    _accounts.add(_MockAccount(user: user, password: password));
    _setupCodes.remove(code);
    return _session(user);
  }

  @override
  Future<void> signOut() async {}

  @override
  Stream<void> get sessionExpired => const Stream.empty();

  static AuthSession _session(User user) => AuthSession(
    user: user,
    tokens: AuthTokens(
      accessToken: 'mock-access-${user.id}',
      refreshToken: 'mock-refresh-${user.id}',
      tokenType: 'bearer',
      expiresIn: 900,
      expiresAt: DateTime.now().add(const Duration(minutes: 15)),
    ),
  );

  _MockAccount? _findByEmail(String email) {
    final normalized = _normalizeEmail(email);
    for (final account in _accounts) {
      if (account.user.email == normalized) return account;
    }
    return null;
  }

  static String _normalizeEmail(String email) => email.trim().toLowerCase();
}

class _MockAccount {
  final User user;
  final String password;

  const _MockAccount({required this.user, required this.password});
}
