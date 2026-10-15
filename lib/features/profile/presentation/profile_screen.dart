import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/theme_cubit.dart';
import 'package:palvo/features/auth/bloc/auth_bloc.dart';
import 'package:palvo/features/profile/widgets/profile_header.dart';
import 'package:palvo/features/profile/widgets/profile_section.dart';
import 'package:palvo/features/profile/widgets/theme_selector.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final user = authState is Authenticated ? authState.user : null;

    // Signing out goes back to sign-in via the app root's AuthBloc listener.
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        backgroundColor: context.palette.background,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 80,
        title: Text(
          AppConstants.you,
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w800,
            color: context.palette.textPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileHeader(
              name: user?.name ?? '',
              email: user?.email ?? '',
              avatarSize: 64,
            ),
            const SizedBox(height: 16),
            ProfileSection(
              title: AppConstants.appearance,
              children: [
                ThemeSelector(
                  value: context.watch<ThemeCubit>().state,
                  onChanged: context.read<ThemeCubit>().setMode,
                ),
              ],
            ),
            const SizedBox(height: 24),
            ProfileSection(
              title: AppConstants.account,
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                  minVerticalPadding: 16,
                  leading: Icon(Icons.logout, color: context.palette.danger),
                  title: Text(
                    AppConstants.signOut,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: context.palette.danger,
                    ),
                  ),
                  onTap: () =>
                      context.read<AuthBloc>().add(const SignOutRequested()),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Center(
              child: Text(
                AppConstants.tagline,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: context.palette.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
