import 'package:flutter/material.dart';
import 'package:palvo/features/auth/data/auth_repository.dart';
import 'package:palvo/features/auth/data/dio_auth_repository.dart';
import 'package:palvo/features/auth/data/fake_auth_repository.dart';

import 'app.dart';

/// Toggle with `--dart-define=USE_FAKE_AUTH=false` to use the real API.
const bool _useFakeAuth = bool.fromEnvironment(
  'USE_FAKE_AUTH',
  defaultValue: true,
);

void main() {
  final AuthRepository authRepository = _useFakeAuth
      ? FakeAuthRepository()
      : DioAuthRepository();

  runApp(PalvoApp(authRepository: authRepository));
}
