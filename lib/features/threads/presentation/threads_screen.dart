import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/features/dms/bloc/direct_messages_cubit.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/profile/data/spaces_route.dart';
import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/features/profile/widgets/profile_section.dart';
import 'package:palvo/features/threads/bloc/threads_cubit.dart';
import 'package:palvo/features/threads/models/thread.dart';
import 'package:palvo/features/threads/presentation/thread_screen.dart';
import 'package:palvo/features/threads/widgets/thread_tile.dart';

/// Threads tab: the threads the user follows, grouped by space, unread
/// first.
class ThreadsScreen extends StatefulWidget {
  const ThreadsScreen({super.key});

  @override
  State<ThreadsScreen> createState() => _ThreadsScreenState();
}

class _ThreadsScreenState extends State<ThreadsScreen> {
  /// Spaces, for the group names and their order. Threads come from the
  /// shared [ThreadsCubit].
  late Future<List<Space>> _spaces = _loadSpaces();

  Future<List<Space>> _loadSpaces() =>
      context.read<SpacesRepository>().getMySpaces();

  Future<void> _refresh() async {
    final spaces = _loadSpaces();
    setState(() => _spaces = spaces);
    await Future.wait([spaces, context.read<ThreadsCubit>().load()]);
  }

  /// "# night-shift", or the name of the person a DM is with.
  String _conversationLabel(ThreadSummary thread) {
    if (!thread.isDirect) return '# ${thread.channelName}';
    try {
      final dms = context.read<DirectMessagesCubit>().state.conversations;
      final dm = dms?.where((d) => d.id == thread.channelId).firstOrNull;
      if (dm != null) return dm.name;
    } on ProviderNotFoundException {
      // Opened on its own (e.g. in a test).
    }
    return AppConstants.directMessageTitle;
  }

  void _open(ThreadSummary thread) {
    Navigator.of(context).push(
      spacesRoute<void>(
        context,
        ThreadScreen(
          spaceId: thread.spaceId,
          conversationId: thread.channelId,
          parentId: thread.parent.id,
          conversationLabel: _conversationLabel(thread),
          parent: thread.parent,
        ),
      ),
    );
  }

  Widget _message(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, color: context.palette.textMuted),
        ),
      ),
    );
  }

  /// Unread first, then most recent reply first.
  static int _byUnreadThenRecent(ThreadSummary a, ThreadSummary b) {
    final unread =
        (b.unreadReplies > 0 ? 1 : 0) - (a.unreadReplies > 0 ? 1 : 0);
    return unread != 0 ? unread : ThreadSummary.byRecent(a, b);
  }

  List<Widget> _buildGroups(List<Space> spaces, List<ThreadSummary> threads) {
    if (threads.isEmpty) return const [_EmptyThreads()];

    final groups = [
      // Keep the spaces in the same order as everywhere else.
      for (final space in spaces)
        (
          space,
          threads.where((t) => t.spaceId == space.id).toList()
            ..sort(_byUnreadThenRecent),
        ),
    ].where((group) => group.$2.isNotEmpty);

    return [
      for (final (space, inSpace) in groups) ...[
        ProfileSection(
          title: space.name,
          children: [
            for (final thread in inSpace)
              ThreadTile(
                key: ValueKey(thread.parent.id),
                thread: thread,
                conversationLabel: _conversationLabel(thread),
                onTap: () => _open(thread),
              ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        backgroundColor: context.palette.background,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 80,
        title: Text(
          AppConstants.threads,
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w800,
            color: context.palette.textPrimary,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            FutureBuilder<List<Space>>(
              future: _spaces,
              builder: (context, spacesSnapshot) =>
                  BlocBuilder<ThreadsCubit, ThreadsState>(
                    builder: (context, state) {
                      final error = spacesSnapshot.error ?? state.error;
                      final spaces = spacesSnapshot.data;
                      final threads = state.threads;
                      if (error != null &&
                          (spaces == null || threads == null)) {
                        return _message(error.toString());
                      }
                      if (spaces == null || threads == null) {
                        return const Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: _buildGroups(spaces, threads),
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown until the user is in a thread.
class _EmptyThreads extends StatelessWidget {
  const _EmptyThreads();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 48, 16, 48),
      child: Column(
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: context.palette.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.forum_outlined,
              size: 44,
              color: context.palette.primary,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            AppConstants.noThreadsTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: context.palette.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            AppConstants.noThreadsBody,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              height: 1.5,
              color: context.palette.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
