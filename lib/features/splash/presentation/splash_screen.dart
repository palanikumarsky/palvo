import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/network/dio_client.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/constants/asset_paths.dart';
import 'package:palvo/mock/mock_config.dart';

/// Shown while AuthBloc is `AuthUnknown`. The app root moves on once the
/// saved session has been checked.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Start a sleeping server booting while the splash and sign-in screens
    // are up, so the first real request doesn't take the full cold start.
    if (!MockConfig.enabled) DioClient.wakeServer(context.read<Dio>());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.primary,
      body: SizedBox.expand(
        child: Image.asset(AssetPaths.splashGif, fit: BoxFit.contain),
      ),
    );
  }
}
