import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/widgets/focus_glow.dart';
import 'package:palvo/core/widgets/page_header.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_colors.dart';
import 'package:palvo/core/widgets/field_styles.dart';
import 'package:palvo/features/channel/presentation/chat_screen.dart';
import 'package:palvo/features/dms/bloc/direct_messages_cubit.dart';
import 'package:palvo/features/home/models/direct_message.dart';
import 'package:palvo/features/members/models/space_member.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/profile/data/spaces_route.dart';
import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/features/profile/widgets/space_tile.dart';

/// Pick someone to message: choose a space (when there's more than one),
/// search its members, tap a person. Opens the conversation in place of this
/// screen, so back returns to where you started.
class NewMessageScreen extends StatefulWidget {
  /// Spaces to pick from; only verified ones are offered.
  final List<Space> spaces;
  final Space? initialSpace;

  /// Left out of the list: you can't message yourself.
  final String? currentUserId;

  const NewMessageScreen({
    super.key,
    required this.spaces,
    this.initialSpace,
    required this.currentUserId,
  });

  @override
  State<NewMessageScreen> createState() => _NewMessageScreenState();
}

class _NewMessageScreenState extends State<NewMessageScreen> {
  final _searchController = TextEditingController();
  late final List<Space> _spaces = widget.spaces
      .where((s) => s.status == SpaceStatus.verified)
      .toList();
  late Space? _space = widget.initialSpace ?? _spaces.firstOrNull;

  /// Members per space id, loaded when the space is first picked.
  final Map<String, Future<List<SpaceMember>>> _members = {};

  /// The person whose conversation is being opened.
  String? _opening;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List<SpaceMember>> _membersOf(Space space) => _members[space.id] ??=
      context.read<SpacesRepository>().getMembers(space.id);

  List<SpaceMember> _visible(List<SpaceMember> members) {
    final query = _searchController.text.trim().toLowerCase();
    return members
        .where(
          (m) =>
              m.userId != widget.currentUserId &&
              m.name.toLowerCase().contains(query),
        )
        .toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  Future<void> _open(Space space, SpaceMember member) async {
    if (_opening != null) return;
    setState(() => _opening = member.userId);
    // Through the shared list when there is one, so Home and the DMs tab
    // pick the new conversation up.
    DirectMessagesCubit? directMessages;
    try {
      directMessages = context.read<DirectMessagesCubit>();
    } on ProviderNotFoundException {
      directMessages = null;
    }
    final repository = context.read<SpacesRepository>();

    try {
      final DirectMessage conversation = directMessages != null
          ? await directMessages.open(space.id, member.userId)
          : await repository.openDirectMessage(space.id, member.userId);
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        spacesRoute<void>(
          context,
          ChatScreen.directMessage(space: space, conversation: conversation),
          fullWidth: true,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _opening = null);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Widget _message(String text) => Padding(
    padding: const EdgeInsets.all(24),
    child: Center(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 15, color: context.palette.textMuted),
      ),
    ),
  );

  Widget _buildPeople(Space space) {
    return FutureBuilder<List<SpaceMember>>(
      future: _membersOf(space),
      builder: (context, snapshot) {
        if (snapshot.hasError) return _message(snapshot.error.toString());
        final members = snapshot.data;
        if (members == null) {
          return const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final people = _visible(members);
        if (people.isEmpty) {
          return _message(
            _searchController.text.trim().isEmpty
                ? AppConstants.noOneToMessage
                : AppConstants.noMatchingMembers,
          );
        }
        return Container(
          decoration: BoxDecoration(
            color: context.palette.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.palette.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < people.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: context.palette.border,
                  ),
                _PersonRow(
                  member: people[i],
                  opening: _opening == people[i].userId,
                  onTap: () => _open(space, people[i]),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final space = _space;

    return Scaffold(
      backgroundColor: context.palette.background,
      body: SafeArea(
        child: Column(
          children: [
            const PageHeader(title: AppConstants.newMessage, close: true),
            Expanded(
              child: space == null
                  ? _message(AppConstants.noSpaces)
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      children: [
                        if (_spaces.length > 1) ...[
                          const FieldLabel(AppConstants.space),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final s in _spaces)
                                ChoiceChip(
                                  label: Text(s.name),
                                  selected: s.id == space.id,
                                  showCheckmark: false,
                                  shape: const StadiumBorder(),
                                  selectedColor: context.palette.primarySoft,
                                  backgroundColor: context.palette.surface,
                                  side: BorderSide(
                                    color: s.id == space.id
                                        ? context.palette.primary
                                        : context.palette.border,
                                  ),
                                  labelStyle: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: s.id == space.id
                                        ? context.palette.primary
                                        : context.palette.textSecondary,
                                  ),
                                  onSelected: (_) => setState(() => _space = s),
                                ),
                            ],
                          ),
                          const SizedBox(height: 20),
                        ],
                        FocusGlow(
                          child: TextField(
                            controller: _searchController,
                            autofocus: true,
                            onTapOutside: (_) =>
                                FocusManager.instance.primaryFocus?.unfocus(),
                            style: TextStyle(
                              fontSize: 15,
                              color: context.palette.textPrimary,
                            ),
                            decoration: filledInputDecoration(
                              context,
                              hint: 'Search people in ${space.name}',
                              prefixIcon: Icon(
                                LucideIcons.search,
                                size: 18,
                                color: context.palette.textMuted,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildPeople(space),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PersonRow extends StatelessWidget {
  final SpaceMember member;
  final bool opening;
  final VoidCallback onTap;

  const _PersonRow({
    required this.member,
    required this.opening,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: member.color,
              child: Text(
                member.initial,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                member.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: context.palette.textPrimary,
                ),
              ),
            ),
            if (opening)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else if (member.isAdmin)
              RoleChip(role: member.role, status: SpaceStatus.verified),
          ],
        ),
      ),
    );
  }
}
