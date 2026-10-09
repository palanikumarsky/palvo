import 'package:equatable/equatable.dart';
import 'package:palvo/features/auth/models/auth_tokens.dart';
import 'package:palvo/features/auth/models/user.dart';

/// Successful sign-in response: the signed-in user and their tokens.
class AuthSession extends Equatable {
  final User user;
  final AuthTokens tokens;

  const AuthSession({required this.user, required this.tokens});

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      user: User.fromJson(json['user'] as Map<String, dynamic>),
      tokens: AuthTokens.fromJson(json['tokens'] as Map<String, dynamic>),
    );
  }

  @override
  List<Object?> get props => [user, tokens];
}
