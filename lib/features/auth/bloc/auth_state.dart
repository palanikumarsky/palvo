part of 'auth_bloc.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Before [AppStarted] has finished. The splash screen shows.
final class AuthUnknown extends AuthState {
  const AuthUnknown();
}

final class Unauthenticated extends AuthState {
  const Unauthenticated();
}

/// Sign in or sign up is running.
final class SignInInProgress extends AuthState {
  const SignInInProgress();
}

/// Sign in or sign up failed. Branch on [code], never on the message.
final class SignInFailure extends AuthState {
  final AuthException error;

  const SignInFailure(this.error);

  String get code => error.code;

  @override
  List<Object?> get props => [error.code, error.retryAfter];
}

final class Authenticated extends AuthState {
  final User user;

  const Authenticated(this.user);

  @override
  List<Object?> get props => [user];
}
