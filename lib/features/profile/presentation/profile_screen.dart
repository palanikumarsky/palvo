import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/theme/app_colors.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_text_styles.dart';
import 'package:palvo/features/auth/bloc/auth_bloc.dart';
import 'package:palvo/features/auth/presentation/signin_screen.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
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
  late final Future<List<Space>> _spaces;

  @override
  void initState() {
    super.initState();
    _spaces = context.read<SpacesRepository>().getMySpaces();
  }

  void _onAuthStateChanged(BuildContext context, AuthState state) {
    if (state is AuthUnauthenticated) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const SignInScreen()),
        (route) => false,
      );
    }
  }

  List<Widget> _buildSpaces(AsyncSnapshot<List<Space>> snapshot) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const [
        Padding(
          padding: EdgeInsets.all(20),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    final spaces = snapshot.data ?? const [];
    final message = snapshot.hasError
        ? snapshot.error.toString()
        : spaces.isEmpty
        ? AppConstants.noSpaces
        : null;
    if (message != null) {
      return [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            message,
            style: const TextStyle(color: Color(0xFF64748B)),
          ),
        ),
      ];
    }

    return [for (final space in spaces) SpaceTile(space: space, onTap: () {})];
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
              FutureBuilder<List<Space>>(
                future: _spaces,
                builder: (context, snapshot) => ProfileSection(
                  title: AppConstants.mySpaces,
                  children: _buildSpaces(snapshot),
                ),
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
