import 'package:equatable/equatable.dart';

class AuthTokens extends Equatable {
  final String accessToken;
  final String refreshToken;
  final String tokenType;

  /// Access token lifetime in seconds, as sent by the API.
  final int expiresIn;

  /// When the access token expires, computed from [expiresIn] at parse time.
  final DateTime expiresAt;

  const AuthTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresIn,
    required this.expiresAt,
  });

  factory AuthTokens.fromJson(Map<String, dynamic> json) {
    final expiresIn = json['expires_in'] as int;
    return AuthTokens(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
      tokenType: json['token_type'] as String,
      expiresIn: expiresIn,
      expiresAt: DateTime.now().add(Duration(seconds: expiresIn)),
    );
  }

  /// What [TokenStorage] writes. Keeps the absolute [expiresAt], since
  /// [expiresIn] is relative to when the tokens were issued.
  Map<String, dynamic> toJson() => {
    'access_token': accessToken,
    'refresh_token': refreshToken,
    'token_type': tokenType,
    'expires_in': expiresIn,
    'expires_at': expiresAt.toIso8601String(),
  };

  factory AuthTokens.fromStorage(Map<String, dynamic> json) {
    return AuthTokens(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
      tokenType: json['token_type'] as String,
      expiresIn: json['expires_in'] as int,
      expiresAt: DateTime.parse(json['expires_at'] as String),
    );
  }

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  /// Value for the `Authorization` header, e.g. `Bearer <token>`.
  String get authorizationHeader => 'Bearer $accessToken';

  // Tokens are left out of props/toString so they never end up in logs.
  @override
  List<Object?> get props => [tokenType, expiresAt];
}
