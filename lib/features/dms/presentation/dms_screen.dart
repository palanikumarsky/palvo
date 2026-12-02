import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/widgets/field_styles.dart';
import 'package:palvo/core/widgets/focus_glow.dart';
import 'package:palvo/core/widgets/page_header.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/features/auth/bloc/current_user.dart';
import 'package:palvo/features/channel/presentation/chat_screen.dart';
import 'package:palvo/features/dms/bloc/direct_messages_cubit.dart';
import 'package:palvo/features/dms/presentation/new_message_screen.dart';
import 'package:palvo/features/home/models/direct_message.dart';
import 'package:palvo/features/home/widgets/direct_message_tile.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/profile/data/spaces_route.dart';
import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/features/profile/widgets/profile_section.dart';

/// All conversations, grouped by space, with a filter.
class DmsScreen extends StatefulWidget {
  const DmsScreen({super.key});

  @override
  State<DmsScreen> createState() => _DmsScreenState();
}

class _DmsScreenState extends State<DmsScreen> {
  final _filterController = TextEditingController();

  /// Spaces, for the group names and their order. Conversations come from
  /// the shared [DirectMessagesCubit].
  late Future<List<Space>> _spaces = _loadSpaces();

  @override
  void initState() {
    super.initState();
    _filterController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  Future<List<Space>> _loadSpaces() =>
      context.read<SpacesRepository>().getMySpaces();

  Future<void> _refresh() async {
    final spaces = _loadSpaces();
    setState(() => _spaces = spaces);
    await Future.wait([spaces, context.read<DirectMessagesCubit>().load()]);
  }

  Future<void> _newMessage() async {
    final spaces = await _spaces;
    if (!mounted) return;
    await Navigator.of(context).push(
      spacesRoute<void>(
        context,
        NewMessageScreen(
          spaces: spaces,
          currentUserId: currentUserIdOf(context),
        ),
        fullscreenDialog: true,
      ),
    );
  }

  void _open(Space space, DirectMessage conversation) {
    Navigator.of(context).push(
      spacesRoute<void>(
        context,
        ChatScreen.directMessage(space: space, conversation: conversation),
        fullWidth: true,
      ),
    );
  }

  bool _matches(DirectMessage dm, String query) =>
      query.isEmpty ||
      dm.name.toLowerCase().contains(query) ||
      (dm.lastMessage?.toLowerCase().contains(query) ?? false);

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

  List<Widget> _buildGroups(List<Space> spaces, List<DirectMessage> dms) {
    if (dms.isEmpty) return [_message(AppConstants.noConversations)];

    final query = _filterController.text.trim().toLowerCase();
    final groups = [
      // Keep the spaces in the same order as everywhere else.
      for (final space in spaces)
        (
          space,
          dms
              .where((dm) => dm.spaceId == space.id && _matches(dm, query))
              .toList()
            ..sort(DirectMessage.byRecent),
        ),
    ].where((group) => group.$2.isNotEmpty).toList();

    if (groups.isEmpty) return [_message(AppConstants.noMatchingConversations)];

    return [
      for (final (space, conversations) in groups) ...[
        ProfileSection(
          title: space.name,
          children: [
            for (final dm in conversations)
              DirectMessageTile(message: dm, onTap: () => _open(space, dm)),
          ],
        ),
        const SizedBox(height: 24),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 28, 16, 24),
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 16),
                child: Row(
                  children: [
                    const Expanded(
                      child: Headline(AppConstants.messages, size: 32),
                    ),
                    PrimaryIconButton(
                      icon: LucideIcons.squarePen,
                      tooltip: AppConstants.newMessage,
                      onPressed: _newMessage,
                    ),
                  ],
                ),
              ),
              FocusGlow(
                child: TextField(
                  controller: _filterController,
                  onTapOutside: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  style: TextStyle(fontSize: 15, color: palette.textPrimary),
                  decoration: filledInputDecoration(
                    context,
                    hint: AppConstants.filterConversations,
                    prefixIcon: Icon(
                      LucideIcons.search,
                      size: 18,
                      color: palette.textMuted,
                    ),
                    suffixIcon: _filterController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: AppConstants.cancel,
                            icon: Icon(
                              LucideIcons.x,
                              size: 18,
                              color: palette.textMuted,
                            ),
                            onPressed: _filterController.clear,
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FutureBuilder<List<Space>>(
                future: _spaces,
                builder: (context, spacesSnapshot) =>
                    BlocBuilder<DirectMessagesCubit, DirectMessagesState>(
                      builder: (context, state) {
                        final error = spacesSnapshot.error ?? state.error;
                        final spaces = spacesSnapshot.data;
                        final dms = state.conversations;
                        if (error != null && (spaces == null || dms == null)) {
                          return _message(error.toString());
                        }
                        if (spaces == null || dms == null) {
                          return const Padding(
                            padding: EdgeInsets.all(32),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: _buildGroups(spaces, dms),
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
