import 'package:flutter/material.dart';
import 'package:palvo/features/auth/data/auth_repository.dart';
import 'package:palvo/features/auth/data/dio_auth_repository.dart';
import 'package:palvo/mock/mock_config.dart';
import 'package:palvo/mock/repositories/mock_auth_repository.dart';

import 'app.dart';

void main() {
  final AuthRepository authRepository = MockConfig.enabled
      ? MockAuthRepository()
      : DioAuthRepository();

  runApp(PalvoApp(authRepository: authRepository));
}
