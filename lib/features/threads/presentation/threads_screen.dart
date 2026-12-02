import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/widgets/app_card.dart';
import 'package:palvo/core/widgets/icon_tile.dart';
import 'package:palvo/core/widgets/page_header.dart';
import 'package:palvo/features/dms/bloc/direct_messages_cubit.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/profile/data/spaces_route.dart';
import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/features/home/widgets/unread_badge.dart';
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
      if (dm != null) return '${dm.name} · ${AppConstants.directMessage}';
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
        fullWidth: true,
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

  /// The space chip that's selected. Defaults to the first space with
  /// threads.
  String? _selectedSpaceId;

  List<Widget> _buildContent(List<Space> spaces, List<ThreadSummary> threads) {
    if (threads.isEmpty) return const [_EmptyThreads()];

    // Spaces with threads, in the same order as everywhere else.
    final withThreads = spaces
        .where((space) => threads.any((t) => t.spaceId == space.id))
        .toList();
    if (withThreads.isEmpty) return const [_EmptyThreads()];
    final selected =
        withThreads.where((s) => s.id == _selectedSpaceId).firstOrNull ??
        withThreads.first;
    final inSpace = threads.where((t) => t.spaceId == selected.id).toList()
      ..sort(_byUnreadThenRecent);

    return [
      SizedBox(
        height: 44,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: withThreads.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final space = withThreads[index];
            final unread = threads
                .where((t) => t.spaceId == space.id && t.unreadReplies > 0)
                .length;
            return _SpaceChip(
              label: space.name,
              unread: unread,
              selected: space.id == selected.id,
              onTap: () => setState(() => _selectedSpaceId = space.id),
            );
          },
        ),
      ),
      const SizedBox(height: 16),
      for (final thread in inSpace) ...[
        ThreadTile(
          key: ValueKey(thread.parent.id),
          thread: thread,
          conversationLabel: _conversationLabel(thread),
          onTap: () => _open(thread),
        ),
        const SizedBox(height: 12),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 28, 16, 24),
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 16),
                child: Headline(AppConstants.threads, size: 32),
              ),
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
                          children: _buildContent(spaces, threads),
                        );
                      },
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Space filter chip with its unread thread count. The selected chip is
/// filled with the text colour.
class _SpaceChip extends StatelessWidget {
  final String label;
  final int unread;
  final bool selected;
  final VoidCallback onTap;

  const _SpaceChip({
    required this.label,
    required this.unread,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: selected ? palette.textPrimary : palette.surface,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? palette.textPrimary : palette.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? palette.background : palette.textPrimary,
                ),
              ),
              if (unread > 0) ...[
                const SizedBox(width: 8),
                UnreadBadge(count: unread),
              ],
            ],
          ),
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
    final palette = context.palette;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
      child: Column(
        children: [
          IconTile(
            icon: LucideIcons.messagesSquare,
            size: 52,
            background: palette.primarySoft,
            foreground: palette.accent,
          ),
          const SizedBox(height: 16),
          Text(
            AppConstants.noThreadsTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            AppConstants.noThreadsBody,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.45,
              color: palette.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
