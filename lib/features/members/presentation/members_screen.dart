import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/features/members/models/join_request.dart';
import 'package:palvo/features/members/models/space_member.dart';
import 'package:palvo/features/members/widgets/join_request_card.dart';
import 'package:palvo/features/members/widgets/member_tile.dart';
import 'package:palvo/features/members/widgets/segmented_tabs.dart';
import 'package:palvo/features/members/presentation/invites_screen.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/profile/data/spaces_route.dart';
import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/features/profile/widgets/profile_section.dart';

/// Members of a space. Owners and admins also get a Requests tab to verify
/// or decline people who asked to join.
class MembersScreen extends StatefulWidget {
  final Space space;

  /// The signed-in user, shown as "(you)" and given no actions.
  final String? currentUserId;

  const MembersScreen({
    super.key,
    required this.space,
    required this.currentUserId,
  });

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  List<SpaceMember>? _members;
  List<JoinRequest>? _requests;
  String? _loadError;
  final Set<String> _busyRequests = {};
  late int _tab = _canManage ? 0 : 1;

  SpacesRepository get _repository => context.read<SpacesRepository>();
  String get _spaceId => widget.space.id;

  bool get _canManage =>
      widget.space.role == SpaceRole.owner ||
      widget.space.role == SpaceRole.admin;

  String? get _myId => widget.currentUserId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        _repository.getMembers(_spaceId),
        if (_canManage) _repository.getJoinRequests(_spaceId),
      ]);
      if (!mounted) return;
      setState(() {
        _members = results[0] as List<SpaceMember>;
        _requests = _canManage ? results[1] as List<JoinRequest> : [];
      });
    } catch (e) {
      if (mounted) setState(() => _loadError = e.toString());
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<bool> _confirm({
    required String title,
    required String body,
    required String action,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(AppConstants.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: context.palette.danger,
            ),
            child: Text(action),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _verify(JoinRequest request) async {
    setState(() => _busyRequests.add(request.id));
    try {
      final member = await _repository.verifyRequest(_spaceId, request.id);
      if (!mounted) return;
      setState(() {
        _requests!.remove(request);
        _members!.add(member);
      });
      _toast('${request.name} is verified');
    } catch (e) {
      if (mounted) _toast(e.toString());
    } finally {
      if (mounted) setState(() => _busyRequests.remove(request.id));
    }
  }

  Future<void> _decline(JoinRequest request) async {
    final ok = await _confirm(
      title: "Decline ${request.name}'s request?",
      body: "They won't be able to join with this invite code.",
      action: AppConstants.decline,
    );
    if (!ok || !mounted) return;

    setState(() => _busyRequests.add(request.id));
    try {
      await _repository.declineRequest(_spaceId, request.id);
      if (mounted) setState(() => _requests!.remove(request));
    } catch (e) {
      if (mounted) _toast(e.toString());
    } finally {
      if (mounted) setState(() => _busyRequests.remove(request.id));
    }
  }

  Future<void> _onMemberAction(SpaceMember member, MemberAction action) async {
    switch (action) {
      case MemberAction.message:
        // TODO: open the DM with this member.
        return;
      case MemberAction.makeAdmin || MemberAction.removeAdmin:
        final role = action == MemberAction.makeAdmin
            ? SpaceRole.admin
            : SpaceRole.member;
        try {
          final updated = await _repository.setMemberRole(
            _spaceId,
            member.userId,
            role,
          );
          if (!mounted) return;
          setState(() {
            final members = _members!;
            members[members.indexOf(member)] = updated;
          });
        } catch (e) {
          if (mounted) _toast(e.toString());
        }
      case MemberAction.remove:
        final ok = await _confirm(
          title: 'Remove ${member.name}?',
          body: AppConstants.removeMemberFooter,
          action: AppConstants.remove,
        );
        if (!ok || !mounted) return;
        try {
          await _repository.removeMember(_spaceId, member.userId);
          if (mounted) setState(() => _members!.remove(member));
        } catch (e) {
          if (mounted) _toast(e.toString());
        }
    }
  }

  /// What the current user may do to [member].
  List<MemberAction> _actionsFor(SpaceMember member) {
    if (member.userId == _myId) return [];
    final myRole = widget.space.role;
    return [
      MemberAction.message,
      // Only the owner promotes or demotes admins.
      if (myRole == SpaceRole.owner && member.role == SpaceRole.member)
        MemberAction.makeAdmin,
      if (myRole == SpaceRole.owner && member.role == SpaceRole.admin)
        MemberAction.removeAdmin,
      // Admins can remove members; the owner can remove anyone else.
      if ((myRole == SpaceRole.owner && member.role != SpaceRole.owner) ||
          (myRole == SpaceRole.admin && !member.isAdmin))
        MemberAction.remove,
    ];
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 1,
          color: context.palette.textMuted,
        ),
      ),
    );
  }

  Widget _message(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, color: context.palette.textMuted),
        ),
      ),
    );
  }

  List<Widget> _buildRequests(List<JoinRequest> requests) {
    if (requests.isEmpty) return [_message(AppConstants.noRequests)];
    return [
      _sectionLabel(AppConstants.waitingForVerification),
      for (final request in requests)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: JoinRequestCard(
            request: request,
            emailDomain: widget.space.allowedEmailDomain,
            busy: _busyRequests.contains(request.id),
            onDecline: () => _decline(request),
            onVerify: () => _verify(request),
          ),
        ),
    ];
  }

  List<Widget> _buildMembers(List<SpaceMember> members) {
    // You first within your group, then by name.
    int byName(SpaceMember a, SpaceMember b) {
      if (a.userId == _myId) return -1;
      if (b.userId == _myId) return 1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    }

    final admins = members.where((m) => m.isAdmin).toList()
      ..sort((a, b) {
        // Owner above admins.
        final rank = a.role.index.compareTo(b.role.index);
        return rank != 0 ? rank : byName(a, b);
      });
    final others = members.where((m) => !m.isAdmin).toList()..sort(byName);

    MemberTile tile(SpaceMember m) => MemberTile(
      member: m,
      isYou: m.userId == _myId,
      actions: _actionsFor(m),
      onAction: (action) => _onMemberAction(m, action),
    );

    return [
      if (admins.isNotEmpty)
        ProfileSection(
          title: AppConstants.ownersAndAdmins,
          children: [for (final m in admins) tile(m)],
        ),
      if (admins.isNotEmpty && others.isNotEmpty) const SizedBox(height: 24),
      if (others.isNotEmpty)
        ProfileSection(
          title: AppConstants.members,
          children: [for (final m in others) tile(m)],
        ),
      if (_canManage) ...[
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            AppConstants.removeMemberFooter,
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              color: context.palette.textMuted,
            ),
          ),
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final members = _members;
    final requests = _requests;
    final loaded = members != null && requests != null;
    final subtitle = members == null
        ? widget.space.name
        : '${widget.space.name} · ${members.length} ${AppConstants.verified}';

    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        backgroundColor: context.palette.surface,
        surfaceTintColor: context.palette.surface,
        scrolledUnderElevation: 0,
        toolbarHeight: 80,
        titleSpacing: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            size: 20,
            color: context.palette.textPrimary,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppConstants.members,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: context.palette.textPrimary,
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 15, color: context.palette.textMuted),
            ),
          ],
        ),
        actions: [
          if (_canManage)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  spacesRoute<void>(
                    context,
                    InvitesScreen(space: widget.space, startWithNewCode: true),
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: context.palette.primary,
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                icon: const Icon(Icons.add, size: 22),
                label: const Text(AppConstants.invite),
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
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        children: [
          if (_canManage) ...[
            SegmentedTabs(
              selectedIndex: _tab,
              onChanged: (index) => setState(() => _tab = index),
              tabs: [
                SegmentedTab(
                  label: AppConstants.requests,
                  badgeCount: requests?.length ?? 0,
                ),
                SegmentedTab(
                  label: AppConstants.members,
                  trailing: members == null ? null : '${members.length}',
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
          if (_loadError != null)
            _message(_loadError!)
          else if (!loaded)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_tab == 0)
            ..._buildRequests(requests)
          else
            ..._buildMembers(members),
        ],
      ),
    );
  }
}
