part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

final class AuthSignInRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthSignInRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

final class AuthSignUpRequested extends AuthEvent {
  final String name;
  final String email;
  final String password;
  final String setupCode;

  const AuthSignUpRequested({
    required this.name,
    required this.email,
    required this.password,
    required this.setupCode,
  });

  @override
  List<Object?> get props => [name, email, password, setupCode];
}

final class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}
