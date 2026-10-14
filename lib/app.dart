import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/theme/app_theme.dart';
import 'package:palvo/core/theme/theme_cubit.dart';
import 'package:palvo/features/auth/bloc/auth_bloc.dart';
import 'package:palvo/features/auth/data/auth_repository.dart';
import 'package:palvo/features/splash/presentation/splash_screen.dart';

class PalvoApp extends StatelessWidget {
  final AuthRepository authRepository;

  const PalvoApp({super.key, required this.authRepository});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<AuthRepository>.value(
      value: authRepository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (context) =>
                AuthBloc(authRepository: context.read<AuthRepository>()),
          ),
          BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) => MaterialApp(
            title: 'Palvo',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            // Status bar icons for screens without an AppBar.
            builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
              value: Theme.of(context).brightness == Brightness.dark
                  ? SystemUiOverlayStyle.light
                  : SystemUiOverlayStyle.dark,
              child: child!,
            ),
            home: const SplashScreen(),
          ),
        ),
      ),
    );
  }
}
