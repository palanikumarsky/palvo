import 'package:flutter/cupertino.dart';
import 'package:palvo/core/constants/asset_paths.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/theme/app_text_styles.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = context.palette.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 50),
          Image.asset(AssetPaths.appLogoIcon, width: 100, height: 100),
          const SizedBox(width: 10),
          Text(
            'Palvo',
            style: TextStyles.primaryBold64.copyWith(color: primary),
          ),
          const SizedBox(height: 20),
          Text(
            'Welcome',
            style: TextStyles.primaryBold24.copyWith(color: primary),
          ),
          // Text('Welcome to Palvo', style: TextStyles.primaryBold24),
          const SizedBox(height: 10),
          Text(
            'Please sign in to continue',
            style: TextStyles.primaryRegular16.copyWith(color: primary),
          ),
        ],
      ),
    );
  }
}
