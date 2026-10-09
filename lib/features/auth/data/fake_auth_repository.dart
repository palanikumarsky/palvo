import 'package:palvo/core/errors/auth_exception.dart';
import 'package:palvo/features/auth/data/auth_repository.dart';
import 'package:palvo/features/auth/models/user.dart';

/// In-memory [AuthRepository] for building the UI before the backend exists.
///
/// NOTE: All data (users, used setup codes, session) lives in memory only and
/// resets every time the app restarts. Credentials below are dummy values.
class FakeAuthRepository implements AuthRepository {
  static const Duration _latency = Duration(seconds: 1);
  static const String _invalidCredentials = 'Invalid email or password';

  final List<_FakeAccount> _accounts = [
    _FakeAccount(
      user: User(
        id: 'u1',
        name: 'Demo User',
        email: 'demo@palvo.com',
        createdAt: DateTime(2026, 1, 1),
      ),
      password: 'Password123',
    ),
    _FakeAccount(
      user: User(
        id: 'u2',
        name: 'Test User',
        email: 'test@palvo.com',
        createdAt: DateTime(2026, 1, 1),
      ),
      password: 'Test12345',
    ),
  ];

  /// One-time setup codes, stored without dashes. Removed once used.
  final Set<String> _setupCodes = {
    'ABCD1234EFGH',
    'PALV0TEST001',
    'WXYZ9876QRST',
  };

  User? _currentUser;
  int _nextId = 3;

  @override
  User? get currentUser => _currentUser;

  @override
  Future<User> signIn({required String email, required String password}) async {
    await Future.delayed(_latency);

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
    await Future.delayed(_latency);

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
    _accounts.add(_FakeAccount(user: user, password: password));
    _setupCodes.remove(code);
    return _currentUser = user;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
  }

  _FakeAccount? _findByEmail(String email) {
    final normalized = _normalizeEmail(email);
    for (final account in _accounts) {
      if (account.user.email == normalized) return account;
    }
    return null;
  }

  static String _normalizeEmail(String email) => email.trim().toLowerCase();
}

class _FakeAccount {
  final User user;
  final String password;

  const _FakeAccount({required this.user, required this.password});
}
