import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/features/auth/bloc/auth_bloc.dart';
import 'package:palvo/features/auth/data/auth_repository.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/splash/presentation/splash_screen.dart';

class PalvoApp extends StatelessWidget {
  final AuthRepository authRepository;
  final SpacesRepository spacesRepository;

  const PalvoApp({
    super.key,
    required this.authRepository,
    required this.spacesRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(value: authRepository),
        RepositoryProvider<SpacesRepository>.value(value: spacesRepository),
      ],
      child: BlocProvider<AuthBloc>(
        create: (context) =>
            AuthBloc(authRepository: context.read<AuthRepository>()),
        child: MaterialApp(
          title: 'Palvo',
          debugShowCheckedModeBanner: false,
          home: const SplashScreen(),
        ),
      ),
    );
  }
}
