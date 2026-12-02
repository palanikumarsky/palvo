import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/constants/asset_paths.dart';
import 'package:palvo/core/layout/breakpoints.dart';
import 'package:palvo/core/theme/app_colors.dart';
import 'package:palvo/core/theme/app_palette.dart';

/// palvo-web's auth layout for wide screens: an indigo brand panel beside
/// the form, which keeps to a 448px column. On narrow screens it's just
/// [child].
class AuthLayout extends StatelessWidget {
  final Widget child;

  const AuthLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!context.isWideLayout) return child;
    return Material(
      color: context.palette.authBackground,
      child: Row(
        children: [
          const Expanded(flex: 11, child: _BrandPanel()),
          Expanded(
            flex: 13,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448),
                child: ClipRect(child: child),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  static const _points = [
    (
      LucideIcons.shieldCheck,
      'Verified members only',
      'Nobody gets in until an admin confirms who they are.',
    ),
    (
      LucideIcons.link2,
      'Invite links, not open doors',
      'People join by invitation and wait for approval.',
    ),
    (
      LucideIcons.building2,
      'Your space owns its data',
      'Conversations belong to your organization or community.',
    ),
  ];

  static const _indigo100 = Color(0xFFE0E7FF);
  static const _indigo200 = Color(0xFFC7D2FE);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF5B55E8), AppColors.primary, Color(0xFF4338CA)],
        ),
      ),
      child: Stack(
        children: [
          // Soft light from the top right.
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0.7, -1),
                  radius: 0.9,
                  colors: [Color(0x24FFFFFF), Color(0x00FFFFFF)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset(
                          AssetPaths.appLogoIcon,
                          width: 72,
                          height: 72,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Text(
                        'palvo',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 48,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -1,
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 576),
                          // Short windows get the headline without the
                          // trust points, rather than a clipped list.
                          child: _pitch(
                            showPoints:
                                MediaQuery.sizeOf(context).height >= 820,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Text(
                    '© ${DateTime.now().year} ${AppConstants.appName}',
                    style: const TextStyle(color: _indigo200, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pitch({required bool showPoints}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your people, always linked.',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 48,
            height: 1.1,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.2,
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Secure team chat for organizations and communities.',
          style: TextStyle(color: _indigo100, fontSize: 18),
        ),
        const SizedBox(height: 24),
        _tagline(),
        if (showPoints) const SizedBox(height: 40),
        if (showPoints)
          for (final (icon, title, body) in _points)
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.white.withValues(alpha: 0.15),
                      ),
                    ),
                    child: Icon(icon, size: 20, color: AppColors.mint),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          body,
                          style: const TextStyle(
                            color: _indigo100,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }

  /// The tagline, with the letters that spell PALVO picked out in mint.
  Widget _tagline() {
    final words = AppConstants.tagline.split(' ');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.mint,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          // Wraps when the panel is narrow, just above the breakpoint.
          Flexible(
            child: Text.rich(
              TextSpan(
                children: [
                  for (final (i, word) in words.indexed) ...[
                    TextSpan(
                      text: word[0],
                      style: const TextStyle(color: AppColors.mint),
                    ),
                    TextSpan(
                      text:
                          word.substring(1) + (i < words.length - 1 ? ' ' : ''),
                    ),
                  ],
                ],
              ),
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
