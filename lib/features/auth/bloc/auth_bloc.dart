import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/errors/auth_exception.dart';
import 'package:palvo/features/auth/data/auth_repository.dart';
import 'package:palvo/features/auth/models/auth_session.dart';
import 'package:palvo/features/auth/models/user.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// App-level session state. Depends only on [AuthRepository].
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  late final StreamSubscription<void> _sessionExpired;

  /// The splash stays up at least this long, so its animation can play.
  final Duration minSplashDuration;

  AuthBloc({
    required AuthRepository authRepository,
    this.minSplashDuration = Duration.zero,
  }) : _authRepository = authRepository,
       super(const AuthUnknown()) {
    on<AppStarted>(_onAppStarted);
    // droppable: a double tap while a request is running is ignored, so only
    // one request is sent.
    on<SignInSubmitted>(_onSignInSubmitted, transformer: droppable());
    on<SignUpSubmitted>(_onSignUpSubmitted, transformer: droppable());
    on<SignOutRequested>(_onSignOutRequested);
    _sessionExpired = _authRepository.sessionExpired.listen((_) {
      if (state is Authenticated) add(const SignOutRequested());
    });
  }

  @override
  Future<void> close() async {
    await _sessionExpired.cancel();
    return super.close();
  }

  Future<void> _onAppStarted(AppStarted event, Emitter<AuthState> emit) async {
    final results = await Future.wait([
      _restoreSession(),
      Future<void>.delayed(minSplashDuration),
    ]);
    final user = results.first as User?;
    emit(user == null ? const Unauthenticated() : Authenticated(user));
  }

  Future<User?> _restoreSession() async {
    try {
      return await _authRepository.restoreSession();
    } catch (_) {
      // Offline or the server didn't answer: sign in again. The tokens are
      // kept unless the server rejected them.
      return null;
    }
  }

  Future<void> _onSignInSubmitted(
    SignInSubmitted event,
    Emitter<AuthState> emit,
  ) => _authenticate(
    emit,
    () => _authRepository.signIn(email: event.email, password: event.password),
  );

  Future<void> _onSignUpSubmitted(
    SignUpSubmitted event,
    Emitter<AuthState> emit,
  ) => _authenticate(
    emit,
    () => _authRepository.signUp(
      name: event.name,
      email: event.email,
      password: event.password,
      setupCode: event.setupCode,
    ),
  );

  Future<void> _authenticate(
    Emitter<AuthState> emit,
    Future<AuthSession> Function() action,
  ) async {
    emit(const SignInInProgress());
    try {
      final session = await action();
      emit(Authenticated(session.user));
    } on AuthException catch (e) {
      emit(SignInFailure(e));
    } catch (_) {
      emit(const SignInFailure(AuthException(AuthException.unknown)));
    }
  }

  Future<void> _onSignOutRequested(
    SignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _authRepository.signOut();
    } catch (_) {
      // Signing out locally should never leave the user stuck signed in.
    }
    emit(const Unauthenticated());
  }
}
