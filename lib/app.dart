import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/di/app_dependencies.dart';
import 'package:palvo/core/di/session_scope.dart';
import 'package:palvo/core/theme/app_theme.dart';
import 'package:palvo/core/theme/theme_cubit.dart';
import 'package:palvo/features/auth/bloc/auth_bloc.dart';
import 'package:palvo/features/auth/data/auth_repository.dart';
import 'package:palvo/features/auth/models/user.dart';
import 'package:palvo/features/auth/presentation/signin_screen.dart';
import 'package:palvo/features/shell/presentation/main_shell.dart';
import 'package:palvo/features/splash/presentation/splash_screen.dart';

/// The top-level screen for each auth state.
enum _Destination { splash, signIn, shell }

_Destination _destinationFor(AuthState state) => switch (state) {
  AuthUnknown() => _Destination.splash,
  Authenticated() => _Destination.shell,
  // Sign-in progress and failures stay on the sign-in screen.
  Unauthenticated() ||
  SignInInProgress() ||
  SignInFailure() => _Destination.signIn,
};

class PalvoApp extends StatefulWidget {
  /// The services and repositories, real or mock. See main.dart.
  final AppDependencies deps;

  /// How long the splash animation plays at launch, at least.
  final Duration minSplashDuration;

  const PalvoApp({
    super.key,
    required this.deps,
    this.minSplashDuration = const Duration(seconds: 3),
  });

  @override
  State<PalvoApp> createState() => _PalvoAppState();
}

class _PalvoAppState extends State<PalvoApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  /// Replaces the whole stack, so e.g. the sign-up screen pushed over
  /// sign-in is gone once signed in, and every pushed route is gone after
  /// signing out.
  void _onDestinationChanged(BuildContext context, AuthState state) {
    final Widget screen = switch (_destinationFor(state)) {
      // TODO: pick the saved space / no-space screen once spaces use the
      // real API.
      _Destination.shell => const MainShell(),
      _Destination.signIn => const SignInScreen(),
      _Destination.splash => const SplashScreen(),
    };
    _navigatorKey.currentState?.pushAndRemoveUntil(
      PageRouteBuilder(
        pageBuilder: (_, _, _) => screen,
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AppDependencies>.value(value: widget.deps),
        RepositoryProvider<AuthRepository>.value(
          value: widget.deps.authRepository,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (context) => AuthBloc(
              authRepository: context.read<AuthRepository>(),
              minSplashDuration: widget.minSplashDuration,
            )..add(const AppStarted()),
          ),
          BlocProvider<ThemeCubit>(
            create: (_) => ThemeCubit(prefs: widget.deps.prefs),
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) => MaterialApp(
            title: 'Palvo',
            debugShowCheckedModeBanner: false,
            navigatorKey: _navigatorKey,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            builder: (context, child) {
              final mediaQuery = MediaQuery.of(context);
              // The system font size would otherwise scale every text size
              // without limit, blowing up the layouts.
              return MediaQuery(
                data: mediaQuery.copyWith(
                  textScaler: mediaQuery.textScaler.clamp(
                    minScaleFactor: 1.0,
                    maxScaleFactor: 1.15,
                  ),
                ),
                child: BlocListener<AuthBloc, AuthState>(
                  listenWhen: (previous, current) =>
                      _destinationFor(previous) != _destinationFor(current),
                  listener: _onDestinationChanged,
                  // Above the navigator, so every route sees the session.
                  child: BlocSelector<AuthBloc, AuthState, User?>(
                    selector: (state) =>
                        state is Authenticated ? state.user : null,
                    builder: (context, user) => SessionScope(
                      user: user,
                      // Status bar icons for screens without an AppBar.
                      child: AnnotatedRegion<SystemUiOverlayStyle>(
                        value: Theme.of(context).brightness == Brightness.dark
                            ? SystemUiOverlayStyle.light
                            : SystemUiOverlayStyle.dark,
                        child: child!,
                      ),
                    ),
                  ),
                ),
              );
            },
            home: const SplashScreen(),
          ),
        ),
      ),
    );
  }
}
