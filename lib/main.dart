import 'package:flutter/material.dart';
import 'package:palvo/features/auth/data/auth_repository.dart';
import 'package:palvo/features/auth/data/dio_auth_repository.dart';
import 'package:palvo/features/profile/data/dio_spaces_repository.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/mock/mock_config.dart';
import 'package:palvo/mock/repositories/mock_auth_repository.dart';
import 'package:palvo/mock/repositories/mock_spaces_repository.dart';

import 'app.dart';

void main() {
  final AuthRepository authRepository = MockConfig.enabled
      ? MockAuthRepository()
      : DioAuthRepository();
  final SpacesRepository spacesRepository = MockConfig.enabled
      ? MockSpacesRepository()
      : DioSpacesRepository();

  runApp(
    PalvoApp(
      authRepository: authRepository,
      spacesRepository: spacesRepository,
    ),
  );
}
