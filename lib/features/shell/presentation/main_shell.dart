import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/widgets/custom_bottom_nav_bar.dart';
import 'package:palvo/features/auth/bloc/current_user.dart';
import 'package:palvo/features/dms/bloc/direct_messages_cubit.dart';
import 'package:palvo/features/dms/presentation/dms_screen.dart';
import 'package:palvo/features/home/presentation/home_screen.dart';
import 'package:palvo/features/profile/data/dio_spaces_repository.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/profile/presentation/profile_screen.dart';
import 'package:palvo/features/threads/presentation/threads_screen.dart';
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

  // Created here so it only exists while signed in, and so the shell can
  // read it for the tab badges.
  late final SpacesRepository _repository;

  /// Conversations, shared by Home, the DMs tab and the DMs badge.
  late final DirectMessagesCubit _directMessages;

  @override
  void initState() {
    super.initState();
    _repository = MockConfig.enabled
        ? MockSpacesRepository()
        : DioSpacesRepository(
            context.read<Dio>(),
            currentUserId: currentUserIdOf(context),
          );
    _directMessages = DirectMessagesCubit(_repository)..load();
  }

  // IndexedStack keeps each tab's state alive when switching.
  final List<Widget> _pages = const [
    HomeScreen(),
    DmsScreen(),
    ThreadsScreen(),
    ProfileScreen(),
  ];

  @override
  void dispose() {
    _directMessages.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<SpacesRepository>.value(
      value: _repository,
      child: BlocProvider<DirectMessagesCubit>.value(
        value: _directMessages,
        child: BlocBuilder<DirectMessagesCubit, DirectMessagesState>(
          buildWhen: (a, b) => a.unreadConversations != b.unreadConversations,
          builder: (context, state) => Scaffold(
            body: IndexedStack(index: _currentIndex, children: _pages),
            bottomNavigationBar: CustomBottomNavBar(
              items: _items(state.unreadConversations),
              currentIndex: _currentIndex,
              onTap: (index) => setState(() => _currentIndex = index),
            ),
          ),
        ),
      ),
    );
  }

  // TODO: badge Threads once threads exist.
  List<BottomNavItem> _items(int unreadConversations) => [
    const BottomNavItem(icon: Icons.home_outlined, label: AppConstants.home),
    BottomNavItem(
      icon: Icons.chat_bubble_outline,
      label: AppConstants.dms,
      badgeCount: unreadConversations,
    ),
    const BottomNavItem(
      icon: Icons.forum_outlined,
      label: AppConstants.threads,
    ),
    const BottomNavItem(icon: Icons.person_outline, label: AppConstants.you),
  ];
}
