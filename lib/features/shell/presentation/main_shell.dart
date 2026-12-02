import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/layout/breakpoints.dart';
import 'package:palvo/core/widgets/custom_bottom_nav_bar.dart';
import 'package:palvo/features/dms/bloc/direct_messages_cubit.dart';
import 'package:palvo/features/dms/presentation/dms_screen.dart';
import 'package:palvo/features/home/presentation/home_screen.dart';
import 'package:palvo/features/profile/presentation/profile_screen.dart';
import 'package:palvo/features/shell/presentation/wide_shell.dart';
import 'package:palvo/features/threads/bloc/threads_cubit.dart';
import 'package:palvo/features/threads/presentation/threads_screen.dart';

/// Root screen after sign-in: the tabs behind the bottom navigation bar, or
/// on wide screens (web, desktop) the sidebar layout of [WideShell].
///
/// The session's repository and cubits come from SessionScope.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  // IndexedStack keeps each tab's state alive when switching.
  final List<Widget> _pages = const [
    HomeScreen(),
    DmsScreen(),
    ThreadsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    if (context.isWideLayout) return const WideShell();
    return BlocSelector<DirectMessagesCubit, DirectMessagesState, int>(
      selector: (state) => state.unreadConversations,
      builder: (context, unreadDms) =>
          BlocSelector<ThreadsCubit, ThreadsState, int>(
            selector: (state) => state.unreadThreads,
            builder: (context, unreadThreads) => Scaffold(
              body: IndexedStack(index: _currentIndex, children: _pages),
              bottomNavigationBar: CustomBottomNavBar(
                items: _items(unreadDms, unreadThreads),
                currentIndex: _currentIndex,
                onTap: (index) => setState(() => _currentIndex = index),
              ),
            ),
          ),
    );
  }

  List<BottomNavItem> _items(int unreadConversations, int unreadThreads) => [
    const BottomNavItem(icon: LucideIcons.house, label: AppConstants.home),
    BottomNavItem(
      icon: LucideIcons.messageCircle,
      label: AppConstants.dms,
      badgeCount: unreadConversations,
    ),
    BottomNavItem(
      icon: LucideIcons.messagesSquare,
      label: AppConstants.threads,
      badgeCount: unreadThreads,
    ),
    const BottomNavItem(icon: LucideIcons.user, label: AppConstants.you),
  ];
}
