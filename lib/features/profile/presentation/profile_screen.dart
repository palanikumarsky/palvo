import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/constants.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/constants/styles.dart';
import 'package:palvo/features/auth/bloc/auth_bloc.dart';
import 'package:palvo/features/auth/presentation/signin_screen.dart';
import 'package:palvo/features/profile/data/sample_spaces.dart';
import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/features/profile/widgets/profile_header.dart';
import 'package:palvo/features/profile/widgets/profile_section.dart';
import 'package:palvo/features/profile/widgets/space_tile.dart';
import 'package:palvo/features/profile/widgets/theme_selector.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // TODO: lift into an app-wide theme controller so it actually changes the theme.
  ThemeMode _themeMode = ThemeMode.system;
  List<Space> _spaces = [];

  @override
  void initState() {
    super.initState();
    // TODO: replace sample data with spaces fetched from the API.
    _spaces = loadSampleSpaces();
  }

  void _onAuthStateChanged(BuildContext context, AuthState state) {
    if (state is AuthUnauthenticated) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const SignInScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;

    return BlocListener<AuthBloc, AuthState>(
      listener: _onAuthStateChanged,
      child: Scaffold(
        backgroundColor: AppColors.lightWhite,
        appBar: AppBar(
          backgroundColor: AppColors.lightWhite,
          scrolledUnderElevation: 0,
          centerTitle: false,
          toolbarHeight: 72,
          title: Text(AppConstants.you, style: TextStyles.blackBold32),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProfileHeader(name: user?.name ?? '', email: user?.email ?? ''),
              const SizedBox(height: 16),
              ProfileSection(
                title: AppConstants.appearance,
                children: [
                  ThemeSelector(
                    value: _themeMode,
                    onChanged: (mode) => setState(() => _themeMode = mode),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ProfileSection(
                title: AppConstants.mySpaces,
                children: _spaces.isEmpty
                    ? const [
                        Padding(
                          padding: EdgeInsets.all(20),
                          child: Text(
                            AppConstants.noSpaces,
                            style: TextStyle(color: Color(0xFF64748B)),
                          ),
                        ),
                      ]
                    : [
                        for (final space in _spaces)
                          SpaceTile(space: space, onTap: () {}),
                      ],
              ),
              const SizedBox(height: 24),
              ProfileSection(
                title: AppConstants.account,
                children: [
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    minVerticalPadding: 16,
                    leading: const Icon(Icons.logout, color: AppColors.danger),
                    title: const Text(
                      AppConstants.signOut,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppColors.danger,
                      ),
                    ),
                    onTap: () => context.read<AuthBloc>().add(
                      const AuthSignOutRequested(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Center(
                child: Text(
                  AppConstants.tagline,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
