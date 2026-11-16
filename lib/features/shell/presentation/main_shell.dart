import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/config/api_config.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/layout/breakpoints.dart';
import 'package:palvo/core/network/auth_interceptor.dart';
import 'package:palvo/core/realtime/realtime_connection.dart';
import 'package:palvo/core/widgets/custom_bottom_nav_bar.dart';
import 'package:palvo/features/auth/bloc/current_user.dart';
import 'package:palvo/features/dms/bloc/direct_messages_cubit.dart';
import 'package:palvo/features/dms/presentation/dms_screen.dart';
import 'package:palvo/features/home/presentation/home_screen.dart';
import 'package:palvo/features/profile/data/dio_spaces_repository.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/profile/presentation/profile_screen.dart';
import 'package:palvo/features/shell/presentation/wide_shell.dart';
import 'package:palvo/features/threads/bloc/threads_cubit.dart';
import 'package:palvo/features/threads/presentation/threads_screen.dart';
import 'package:palvo/mock/mock_config.dart';
import 'package:palvo/mock/repositories/mock_spaces_repository.dart';

/// Root screen after sign-in: the tabs behind the bottom navigation bar, or
/// on wide screens (web, desktop) the sidebar layout of [WideShell].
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

  /// Live updates, open for as long as the user is signed in.
  RealtimeConnection? _realtime;

  /// Conversations, shared by Home, the DMs tab and the DMs badge.
  late final DirectMessagesCubit _directMessages;

  /// Followed threads, shared by the Threads tab and its badge.
  late final ThreadsCubit _threads;

  @override
  void initState() {
    super.initState();
    if (MockConfig.enabled) {
      _repository = MockSpacesRepository();
    } else {
      _realtime = _connectRealtime();
      _repository = DioSpacesRepository(
        context.read<Dio>(),
        currentUserId: currentUserIdOf(context),
        realtime: _realtime,
      );
    }
    _directMessages = DirectMessagesCubit(_repository)..load();
    _threads = ThreadsCubit(_repository)..load();
  }

  RealtimeConnection? _connectRealtime() {
    if (!ApiConfig.isConfigured) return null;
    final AuthInterceptor auth;
    try {
      auth = context.read<AuthInterceptor>();
    } on ProviderNotFoundException {
      return null;
    }
    return SocketIoConnection(
      readTokens: auth.readTokens,
      refreshSession: auth.refreshSession,
      endSession: auth.endSession,
    );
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
    _threads.close();
    _realtime?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<SpacesRepository>.value(
      value: _repository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<DirectMessagesCubit>.value(value: _directMessages),
          BlocProvider<ThreadsCubit>.value(value: _threads),
        ],
        child: context.isWideLayout
            ? const WideShell()
            : BlocBuilder<DirectMessagesCubit, DirectMessagesState>(
                buildWhen: (a, b) =>
                    a.unreadConversations != b.unreadConversations,
                builder: (context, dms) =>
                    BlocBuilder<ThreadsCubit, ThreadsState>(
                      buildWhen: (a, b) => a.unreadThreads != b.unreadThreads,
                      builder: (context, threads) => Scaffold(
                        body: IndexedStack(
                          index: _currentIndex,
                          children: _pages,
                        ),
                        bottomNavigationBar: CustomBottomNavBar(
                          items: _items(
                            dms.unreadConversations,
                            threads.unreadThreads,
                          ),
                          currentIndex: _currentIndex,
                          onTap: (index) =>
                              setState(() => _currentIndex = index),
                        ),
                      ),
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
