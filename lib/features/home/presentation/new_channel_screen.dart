import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_colors.dart';
import 'package:palvo/core/utils/slug.dart';
import 'package:palvo/core/widgets/field_styles.dart';
import 'package:palvo/features/home/models/channel.dart';
import 'package:palvo/features/members/models/space_member.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/profile/models/space.dart';

/// Form for creating a channel in [space]. Pops with the created [Channel].
class NewChannelScreen extends StatefulWidget {
  final Space space;

  /// Left out of "Add people": the creator is added automatically.
  final String? currentUserId;

  const NewChannelScreen({
    super.key,
    required this.space,
    required this.currentUserId,
  });

  @override
  State<NewChannelScreen> createState() => _NewChannelScreenState();
}

class _NewChannelScreenState extends State<NewChannelScreen> {
  static const _maxNameLength = 80;

  final _nameController = TextEditingController();
  final _searchController = TextEditingController();
  bool _isPrivate = false;
  bool _adminsOnlyPost = false;
  final List<SpaceMember> _people = [];
  List<SpaceMember>? _members;
  bool _submitting = false;

  bool get _canManage =>
      widget.space.role == SpaceRole.owner ||
      widget.space.role == SpaceRole.admin;

  String get _slug {
    final slug = slugify(_nameController.text);
    return slug.length > _maxNameLength
        ? slug.substring(0, _maxNameLength)
        : slug;
  }

  @override
  void initState() {
    super.initState();
    _nameController.addListener(() => setState(() {}));
    _searchController.addListener(() => setState(() {}));
    _loadMembers();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMembers() async {
    try {
      final members = await context.read<SpacesRepository>().getMembers(
        widget.space.id,
      );
      if (mounted) setState(() => _members = members);
    } catch (_) {
      // Search just shows nothing; the channel can still be created.
      if (mounted) setState(() => _members = const []);
    }
  }

  List<SpaceMember> get _matches {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return [];
    return (_members ?? <SpaceMember>[])
        .where(
          (m) =>
              m.userId != widget.currentUserId &&
              !_people.contains(m) &&
              m.name.toLowerCase().contains(query),
        )
        .toList();
  }

  void _add(SpaceMember member) {
    setState(() => _people.add(member));
    _searchController.clear();
  }

  Future<void> _create() async {
    setState(() => _submitting = true);
    try {
      final channel = await context.read<SpacesRepository>().createChannel(
        widget.space.id,
        name: _slug,
        isPrivate: _isPrivate,
        adminsOnlyPost: _canManage && _adminsOnlyPost,
        // You created it, so you're always in it.
        memberIds: _isPrivate
            ? [?widget.currentUserId, for (final m in _people) m.userId]
            : [],
      );
      if (mounted) Navigator.of(context).pop(channel);
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final slug = _slug;

    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        backgroundColor: context.palette.surface,
        surfaceTintColor: context.palette.surface,
        scrolledUnderElevation: 0,
        toolbarHeight: 72,
        titleSpacing: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: context.palette.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          AppConstants.newChannel,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: context.palette.textPrimary,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FilledButton(
              onPressed: slug.isEmpty || _submitting ? null : _create,
              style: FilledButton.styleFrom(
                backgroundColor: context.palette.primary,
                minimumSize: const Size(88, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: _submitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    )
                  : const Text(AppConstants.create),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 1,
            color: context.palette.border,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        children: [
          const FieldLabel(AppConstants.name),
          TextField(
            controller: _nameController,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            style: TextStyle(fontSize: 18, color: context.palette.textPrimary),
            decoration: filledInputDecoration(
              context,
              hint: AppConstants.channelNameHint,
              // Matches the channel list: # for public, lock for private.
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 20, right: 8),
                child: _isPrivate
                    ? Icon(
                        Icons.lock_outline,
                        size: 22,
                        color: context.palette.textSecondary,
                      )
                    : Text(
                        '#',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: context.palette.textSecondary,
                        ),
                      ),
              ),
            ),
          ),
          if (slug.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text.rich(
              TextSpan(
                text: '${AppConstants.willBeSavedAs} ',
                children: [
                  if (_isPrivate)
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 2),
                        child: Icon(
                          Icons.lock_outline,
                          size: 15,
                          color: context.palette.textPrimary,
                        ),
                      ),
                    ),
                  TextSpan(
                    text: _isPrivate ? slug : '#$slug',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: context.palette.textPrimary,
                    ),
                  ),
                ],
              ),
              style: TextStyle(fontSize: 14, color: context.palette.textMuted),
            ),
          ],
          const SizedBox(height: 24),
          Container(
            decoration: BoxDecoration(
              color: context.palette.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.palette.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _SwitchRow(
                  icon: Icons.lock_outline,
                  title: AppConstants.private,
                  subtitle: AppConstants.privateHint,
                  value: _isPrivate,
                  onChanged: (v) => setState(() => _isPrivate = v),
                ),
                // Only owners and admins can restrict posting.
                if (_canManage) ...[
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: context.palette.border,
                  ),
                  _SwitchRow(
                    icon: Icons.campaign_outlined,
                    title: AppConstants.adminsOnlyPost,
                    subtitle: AppConstants.adminsOnlyPostHint,
                    value: _adminsOnlyPost,
                    onChanged: (v) => setState(() => _adminsOnlyPost = v),
                  ),
                ],
              ],
            ),
          ),
          // Public channels are open to everyone, so there's no one to add.
          if (_isPrivate) ...[
            const SizedBox(height: 24),
            const FieldLabel(AppConstants.addPeople),
            _PeoplePicker(
              people: _people,
              searchController: _searchController,
              onRemove: (m) => setState(() => _people.remove(m)),
            ),
            if (_searchController.text.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              _Suggestions(matches: _matches, onSelected: _add),
            ],
            const SizedBox(height: 12),
            Text(
              "You're added automatically. Only verified members of "
              '${widget.space.name} can be added.',
              style: TextStyle(
                fontSize: 14,
                height: 1.4,
                color: context.palette.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 12, 14),
        child: Row(
          children: [
            Icon(icon, size: 24, color: context.palette.textSecondary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: context.palette.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: context.palette.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeTrackColor: context.palette.primary,
              inactiveTrackColor: context.palette.textHint,
              thumbColor: const WidgetStatePropertyAll(AppColors.white),
              trackOutlineColor: const WidgetStatePropertyAll(
                Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Chips for the people already added, with a search field underneath.
class _PeoplePicker extends StatelessWidget {
  final List<SpaceMember> people;
  final TextEditingController searchController;
  final ValueChanged<SpaceMember> onRemove;

  const _PeoplePicker({
    required this.people,
    required this.searchController,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (people.isNotEmpty)
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final m in people)
                  _PersonChip(member: m, onRemove: () => onRemove(m)),
              ],
            ),
          TextField(
            controller: searchController,
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            style: TextStyle(fontSize: 18, color: context.palette.textPrimary),
            decoration: InputDecoration(
              hintText: AppConstants.searchMembers,
              hintStyle: TextStyle(color: context.palette.textHint),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonChip extends StatelessWidget {
  final SpaceMember member;
  final VoidCallback onRemove;

  const _PersonChip({required this.member, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 6, 4, 6),
      decoration: BoxDecoration(
        color: context.palette.surfaceMuted,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: member.color,
            child: Text(
              member.initial,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              member.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: context.palette.textPrimary,
              ),
            ),
          ),
          IconButton(
            onPressed: onRemove,
            tooltip: 'Remove ${member.name}',
            visualDensity: VisualDensity.compact,
            icon: Icon(
              Icons.close,
              size: 18,
              color: context.palette.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Suggestions extends StatelessWidget {
  final List<SpaceMember> matches;
  final ValueChanged<SpaceMember> onSelected;

  const _Suggestions({required this.matches, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    // A Material, not a decorated Container, so ListTile ink splashes paint
    // on the card instead of underneath its background.
    return Material(
      color: context.palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: context.palette.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: matches.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                AppConstants.noMatchingMembers,
                style: TextStyle(color: context.palette.textMuted),
              ),
            )
          : Column(
              children: [
                for (final m in matches)
                  ListTile(
                    onTap: () => onSelected(m),
                    leading: CircleAvatar(
                      backgroundColor: m.color,
                      child: Text(
                        m.initial,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    title: Text(
                      m.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
    );
  }
}
