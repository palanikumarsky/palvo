@Tags(['bloc'])
library;

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:palvo/core/errors/auth_exception.dart';
import 'package:palvo/features/auth/bloc/auth_bloc.dart';
import 'package:palvo/features/auth/data/auth_repository.dart';
import 'package:palvo/features/auth/models/auth_session.dart';
import 'package:palvo/features/auth/models/auth_tokens.dart';
import 'package:palvo/features/auth/models/user.dart';

final _user = User(
  id: 'u1',
  name: 'Ravi',
  email: 'ravi@palvo.com',
  createdAt: DateTime.utc(2026),
);

class _FakeRepository implements AuthRepository {
  User? restored;
  Object? restoreError;
  Object? signInError;
  int signInCalls = 0;
  Completer<void>? signInGate;

  @override
  Future<User?> restoreSession() async {
    if (restoreError != null) throw restoreError!;
    return restored;
  }

  @override
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    await signInGate?.future;
    if (signInError != null) throw signInError!;
    return AuthSession(
      user: _user,
      tokens: AuthTokens(
        accessToken: 'a',
        refreshToken: 'r',
        tokenType: 'bearer',
        expiresIn: 900,
        expiresAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<AuthSession> signUp({
    required String name,
    required String email,
    required String password,
    required String setupCode,
  }) => throw UnimplementedError();

  @override
  Future<void> signOut() async {}

  final expired = StreamController<void>.broadcast();

  @override
  Stream<void> get sessionExpired => expired.stream;
}

Future<List<AuthState>> _statesAfter(
  AuthBloc bloc,
  void Function() act, {
  required int count,
}) {
  final states = bloc.stream.take(count).toList();
  act();
  return states;
}

void main() {
  late _FakeRepository repo;
  late AuthBloc bloc;

  setUp(() {
    repo = _FakeRepository();
    bloc = AuthBloc(authRepository: repo);
  });

  tearDown(() => bloc.close());

  test('starts unknown', () => expect(bloc.state, const AuthUnknown()));

  group('AppStarted', () {
    test('no saved session → Unauthenticated', () async {
      expect(
        await _statesAfter(bloc, () => bloc.add(const AppStarted()), count: 1),
        [const Unauthenticated()],
      );
    });

    test('valid saved session → Authenticated', () async {
      repo.restored = _user;
      expect(
        await _statesAfter(bloc, () => bloc.add(const AppStarted()), count: 1),
        [Authenticated(_user)],
      );
    });

    test('server unreachable → Unauthenticated', () async {
      repo.restoreError = const AuthException(AuthException.network);
      expect(
        await _statesAfter(bloc, () => bloc.add(const AppStarted()), count: 1),
        [const Unauthenticated()],
      );
    });
  });

  group('SignInSubmitted', () {
    const submit = SignInSubmitted(email: 'ravi@palvo.com', password: 'x');

    test('success → in progress, then Authenticated', () async {
      expect(await _statesAfter(bloc, () => bloc.add(submit), count: 2), [
        const SignInInProgress(),
        Authenticated(_user),
      ]);
    });

    test('failure → SignInFailure with the code', () async {
      repo.signInError = const AuthException(AuthException.invalidCredentials);
      final states = await _statesAfter(bloc, () => bloc.add(submit), count: 2);
      expect(states.first, const SignInInProgress());
      expect((states.last as SignInFailure).code, 'invalid_credentials');
    });

    test('a double tap sends one request', () async {
      repo.signInGate = Completer();
      bloc
        ..add(submit)
        ..add(submit);
      await Future<void>.delayed(Duration.zero);
      repo.signInGate!.complete();
      await bloc.stream.firstWhere((s) => s is Authenticated);
      expect(repo.signInCalls, 1);
    });
  });
}
