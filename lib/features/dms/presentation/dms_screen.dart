import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_colors.dart';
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
  static const _muted = Color(0xFF64748B);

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
          style: const TextStyle(fontSize: 15, color: _muted),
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 80,
        title: const Text(
          AppConstants.messages,
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w800,
            color: Color(0xFF111729),
          ),
        ),
        actions: [
          IconButton(
            tooltip: AppConstants.newMessage,
            onPressed: _newMessage,
            icon: const Icon(
              Icons.edit_outlined,
              size: 26,
              color: Color(0xFF111729),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            TextField(
              controller: _filterController,
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              style: const TextStyle(fontSize: 17, color: Color(0xFF111729)),
              decoration: InputDecoration(
                hintText: AppConstants.filterConversations,
                hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
                prefixIcon: const Icon(Icons.search, color: _muted),
                suffixIcon: _filterController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close, color: _muted),
                        onPressed: _filterController.clear,
                      ),
                filled: true,
                fillColor: const Color(0xFFEBEDF2),
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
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
    );
  }
}
