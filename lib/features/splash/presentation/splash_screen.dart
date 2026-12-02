import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/di/app_dependencies.dart';
import 'package:palvo/core/theme/app_colors.dart';
import 'package:palvo/core/constants/asset_paths.dart';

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
    context.read<AppDependencies>().wakeServer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.splash,
      body: SizedBox.expand(
        child: Image.asset(AssetPaths.splashGif, fit: BoxFit.contain),
      ),
    );
  }
}
