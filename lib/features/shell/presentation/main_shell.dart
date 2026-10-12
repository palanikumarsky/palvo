import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/widgets/custom_bottom_nav_bar.dart';
import 'package:palvo/features/home/presentation/home_screen.dart';
import 'package:palvo/features/profile/data/dio_spaces_repository.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/profile/presentation/profile_screen.dart';
import 'package:palvo/mock/mock_config.dart';
import 'package:palvo/mock/repositories/mock_spaces_repository.dart';

/// Root screen after sign-in: hosts the tabs behind the bottom navigation bar.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  // TODO: replace placeholder counts with real unread counts.
  final List<BottomNavItem> _items = const [
    BottomNavItem(icon: Icons.home_outlined, label: AppConstants.home),
    BottomNavItem(icon: Icons.chat_bubble_outline, label: AppConstants.dms),
    BottomNavItem(icon: Icons.forum_outlined, label: AppConstants.threads),
    BottomNavItem(icon: Icons.person_outline, label: AppConstants.you),
  ];

  // IndexedStack keeps each tab's state alive when switching.
  final List<Widget> _pages = const [
    HomeScreen(),
    _PlaceholderPage(title: AppConstants.dms),
    _PlaceholderPage(title: AppConstants.threads),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    // Scoped here so it only exists while signed in.
    return RepositoryProvider<SpacesRepository>(
      create: (_) =>
          MockConfig.enabled ? MockSpacesRepository() : DioSpacesRepository(),
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: _pages),
        bottomNavigationBar: CustomBottomNavBar(
          items: _items,
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
        ),
      ),
    );
  }
}

class _PlaceholderPage extends StatelessWidget {
  final String title;

  const _PlaceholderPage({required this.title});

  @override
  Widget build(BuildContext context) {
    return SafeArea(child: Center(child: Text(title)));
  }
}
