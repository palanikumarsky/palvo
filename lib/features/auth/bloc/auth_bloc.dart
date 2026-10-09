import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/errors/auth_exception.dart';
import 'package:palvo/features/auth/data/auth_repository.dart';
import 'package:palvo/features/auth/models/user.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// App-level session state. Depends only on [AuthRepository].
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  static const String _genericError = 'Something went wrong. Please try again.';

  final AuthRepository _authRepository;

  AuthBloc({required AuthRepository authRepository})
    : _authRepository = authRepository,
      super(const AuthInitial()) {
    on<AuthSignInRequested>(_onSignInRequested);
    on<AuthSignUpRequested>(_onSignUpRequested);
    on<AuthSignOutRequested>(_onSignOutRequested);
  }

  Future<void> _onSignInRequested(
    AuthSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _run(
      emit,
      () =>
          _authRepository.signIn(email: event.email, password: event.password),
    );
  }

  Future<void> _onSignUpRequested(
    AuthSignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _run(
      emit,
      () => _authRepository.signUp(
        name: event.name,
        email: event.email,
        password: event.password,
        setupCode: event.setupCode,
      ),
    );
  }

  Future<void> _onSignOutRequested(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _authRepository.signOut();
    } catch (_) {
      // Signing out locally should never leave the user stuck signed in.
    }
    emit(const AuthUnauthenticated());
  }

  /// Shared loading / success / failure flow for sign in and sign up.
  Future<void> _run(
    Emitter<AuthState> emit,
    Future<User> Function() action,
  ) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    try {
      emit(AuthAuthenticated(await action()));
    } on AuthException catch (e) {
      emit(AuthFailure(e.message));
    } catch (_) {
      emit(const AuthFailure(_genericError));
    }
  }
}
