part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Sent once at launch to restore a saved session.
final class AppStarted extends AuthEvent {
  const AppStarted();
}

final class SignInSubmitted extends AuthEvent {
  final String email;
  final String password;

  const SignInSubmitted({required this.email, required this.password});

  // The password is left out so it never ends up in logs.
  @override
  List<Object?> get props => [email];
}

final class SignUpSubmitted extends AuthEvent {
  final String name;
  final String email;
  final String password;
  final String setupCode;

  const SignUpSubmitted({
    required this.name,
    required this.email,
    required this.password,
    required this.setupCode,
  });

  @override
  List<Object?> get props => [name, email];
}

final class SignOutRequested extends AuthEvent {
  const SignOutRequested();
}
