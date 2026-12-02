import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/constants/asset_paths.dart';
import 'package:palvo/core/layout/breakpoints.dart';
import 'package:palvo/core/theme/app_palette.dart';

/// Large tinted circle in the top-right corner behind onboarding screens.
/// Indigo by default; status screens pass amber or mint.
class AuthBackdrop extends StatelessWidget {
  final Color? color;

  /// The small mint dot next to the circle on Sign in.
  final bool showDot;

  const AuthBackdrop({super.key, this.color, this.showDot = false});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final tint = (color ?? palette.primary).withValues(
      alpha: dark ? 0.14 : 0.12,
    );
    // The wide layout's brand panel takes its place.
    if (context.isWideLayout) return const SizedBox.shrink();
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            Positioned(
              top: -150,
              right: -170,
              child: Container(
                width: 400,
                height: 400,
                decoration: BoxDecoration(shape: BoxShape.circle, color: tint),
              ),
            ),
            if (showDot)
              Positioned(
                top: MediaQuery.paddingOf(context).top + 64,
                right: 44,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: palette.mint,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// App icon with the lowercase "palvo" wordmark.
class AuthLogo extends StatelessWidget {
  const AuthLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(AssetPaths.appLogoIcon, width: 44, height: 44),
        ),
        const SizedBox(width: 10),
        Text(
          AppConstants.appName.toLowerCase(),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            color: context.palette.textPrimary,
          ),
        ),
      ],
    );
  }
}

/// "New to Palvo? Create an account" style line with a tappable action.
class AuthFooterLink extends StatelessWidget {
  final String prompt;
  final String action;
  final VoidCallback onTap;

  const AuthFooterLink({
    super.key,
    required this.prompt,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    // Wraps onto two lines with large text instead of overflowing.
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(prompt, style: TextStyle(fontSize: 14, color: palette.textMuted)),
        // A 44px tall target around the short link text.
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Center(
                widthFactor: 1,
                child: Text(
                  action,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: palette.accent,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
