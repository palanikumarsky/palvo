import 'package:palvo/core/errors/auth_exception.dart';
import 'package:palvo/features/auth/data/auth_repository.dart';
import 'package:palvo/features/auth/models/user.dart';
import 'package:palvo/mock/fixtures/users.dart';
import 'package:palvo/mock/mock_config.dart';

/// In-memory [AuthRepository] for building the UI before the backend exists.
///
/// NOTE: All data (users, used setup codes, session) lives in memory only and
/// resets every time the app restarts. Every fixture user signs in with
/// [mockPassword].
class MockAuthRepository implements AuthRepository {
  static const String _invalidCredentials = 'Invalid email or password';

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

  User? _currentUser;
  late int _nextId = _accounts.length + 1;

  @override
  User? get currentUser => _currentUser;

  @override
  Future<User> signIn({required String email, required String password}) async {
    await Future.delayed(delay);

    final error = scenario.signInError;
    if (error != null) throw AuthException(error);

    final account = _findByEmail(email);
    // Same message for unknown email and wrong password, so we don't leak
    // which emails are registered.
    if (account == null || account.password != password) {
      throw const AuthException(_invalidCredentials);
    }
    return _currentUser = account.user;
  }

  @override
  Future<User> signUp({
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
      throw const AuthException('An account with this email already exists');
    }

    final code = setupCode.replaceAll('-', '').trim().toUpperCase();
    if (!_setupCodes.contains(code)) {
      throw const AuthException('Invalid or already used setup code');
    }

    final user = User(
      id: 'u${_nextId++}',
      name: name.trim(),
      email: normalizedEmail,
      createdAt: DateTime.now(),
    );
    _accounts.add(_MockAccount(user: user, password: password));
    _setupCodes.remove(code);
    return _currentUser = user;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
  }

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
