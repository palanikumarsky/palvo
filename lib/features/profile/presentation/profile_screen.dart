import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/theme_cubit.dart';
import 'package:palvo/features/auth/bloc/auth_bloc.dart';
import 'package:palvo/features/auth/models/user.dart';
import 'package:palvo/features/profile/widgets/profile_header.dart';
import 'package:palvo/features/profile/widgets/profile_section.dart';
import 'package:palvo/features/profile/widgets/theme_selector.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    // Only the user matters here, so other auth state changes don't rebuild.
    final user = context.select<AuthBloc, User?>((bloc) {
      final state = bloc.state;
      return state is Authenticated ? state.user : null;
    });

    // Signing out goes back to sign-in via the app root's AuthBloc listener.
    return Scaffold(
      backgroundColor: palette.background,
      body: Stack(
        children: [
          // Decorative tint behind the title and profile card.
          Positioned(
            top: -140,
            right: -220,
            child: Container(
              width: 440,
              height: 440,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: palette.primary.withValues(alpha: 0.14),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  sliver: SliverList.list(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Text(
                          AppConstants.you,
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1,
                            height: 1.2,
                            color: palette.textPrimary,
                          ),
                        ),
                      ),
                      ProfileHeader(
                        name: user?.name ?? '',
                        email: user?.email ?? '',
                      ),
                      const SizedBox(height: 26),
                      ProfileSection(
                        title: AppConstants.appearance,
                        children: [
                          ThemeSelector(
                            value: context.watch<ThemeCubit>().state,
                            onChanged: context.read<ThemeCubit>().setMode,
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      ProfileSection(
                        title: AppConstants.account,
                        children: [
                          _SignOutRow(
                            onTap: () => context.read<AuthBloc>().add(
                              const SignOutRequested(),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Pins the tagline to the bottom when the content is short.
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 32, 20, 20),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: AppConstants.appName.toLowerCase(),
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: palette.textSecondary,
                              ),
                            ),
                            const TextSpan(text: ' · ${AppConstants.tagline}'),
                          ],
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: palette.textMuted,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SignOutRow extends StatelessWidget {
  final VoidCallback onTap;

  const _SignOutRow({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: onTap,
      child: Container(
        // A minimum so larger system text grows the row instead of clipping.
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: palette.dangerTile,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(LucideIcons.logOut, size: 18, color: palette.danger),
            ),
            const SizedBox(width: 12),
            Text(
              AppConstants.signOut,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: palette.danger,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
