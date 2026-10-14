import 'package:animated_splash_screen/animated_splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/constants/asset_paths.dart';
import 'package:palvo/features/auth/presentation/signin_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedSplashScreen(
      duration: 3000,
      splash: AssetPaths.splashGif,
      splashIconSize: 2000.0,
      nextScreen: const SignInScreen(),
      splashTransition: SplashTransition.fadeTransition,
      backgroundColor: context.palette.primary,
    );
  }
}
