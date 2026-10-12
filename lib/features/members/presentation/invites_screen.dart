import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_colors.dart';
import 'package:palvo/core/utils/time_ago.dart';
import 'package:palvo/features/members/models/invite_code.dart';
import 'package:palvo/features/members/widgets/new_invite_sheet.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/features/profile/widgets/profile_section.dart';

/// Single-use invite codes of a space: active ones can be revoked, the rest
/// are history.
class InvitesScreen extends StatefulWidget {
  final Space space;

  /// Opens the new-code sheet as soon as the screen appears.
  final bool startWithNewCode;

  const InvitesScreen({
    super.key,
    required this.space,
    this.startWithNewCode = false,
  });

  @override
  State<InvitesScreen> createState() => _InvitesScreenState();
}

class _InvitesScreenState extends State<InvitesScreen> {
  static const _text = Color(0xFF111729);
  static const _muted = Color(0xFF64748B);

  List<InviteCode>? _invites;
  String? _loadError;

  SpacesRepository get _repository => context.read<SpacesRepository>();

  @override
  void initState() {
    super.initState();
    _load();
    if (widget.startWithNewCode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _newCode();
      });
    }
  }

  Future<void> _load() async {
    try {
      final invites = await _repository.getInvites(widget.space.id);
      if (mounted) setState(() => _invites = invites);
    } catch (e) {
      if (mounted) setState(() => _loadError = e.toString());
    }
  }

  Future<void> _newCode() async {
    final created = await NewInviteSheet.show(context, widget.space);
    if (created == null || !mounted) return;
    // Reload rather than insert: the list never carries the full code.
    await _load();
  }

  Future<void> _revoke(InviteCode invite) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Revoke "${invite.label}"?'),
        content: const Text("The code will stop working straight away."),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(AppConstants.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text(AppConstants.revoke),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      final revoked = await _repository.revokeInvite(
        widget.space.id,
        invite.id,
      );
      if (!mounted) return;
      setState(() {
        final invites = _invites!;
        invites[invites.indexOf(invite)] = revoked;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Widget _message(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, color: _muted),
        ),
      ),
    );
  }

  List<Widget> _buildLists(List<InviteCode> invites) {
    final now = DateTime.now();
    final active = invites
        .where((i) => i.statusAt(now) == InviteStatus.active)
        .toList();
    final history = invites
        .where((i) => i.statusAt(now) != InviteStatus.active)
        .toList();

    return [
      ProfileSection(
        title: AppConstants.active,
        children: active.isEmpty
            ? [_message(AppConstants.noActiveInvites)]
            : [
                for (final invite in active)
                  _InviteTile(
                    invite: invite,
                    now: now,
                    onRevoke: () => _revoke(invite),
                  ),
              ],
      ),
      if (history.isNotEmpty) ...[
        const SizedBox(height: 24),
        ProfileSection(
          title: AppConstants.history,
          children: [
            for (final invite in history) _InviteTile(invite: invite, now: now),
          ],
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final invites = _invites;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        surfaceTintColor: AppColors.white,
        scrolledUnderElevation: 0,
        toolbarHeight: 80,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: _text),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              AppConstants.invites,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: _text,
              ),
            ),
            Text(
              '${widget.space.name} · ${AppConstants.singleUseCodes}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, color: _muted),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FilledButton.icon(
              onPressed: _newCode,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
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
              label: const Text(AppConstants.newItem),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: Color(0xFFE5E7EB)),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
        children: [
          if (_loadError != null)
            _message(_loadError!)
          else if (invites == null)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            ..._buildLists(invites),
        ],
      ),
    );
  }
}

class _InviteTile extends StatelessWidget {
  final InviteCode invite;
  final DateTime now;
  final VoidCallback? onRevoke;

  const _InviteTile({required this.invite, required this.now, this.onRevoke});

  String get _subtitle {
    final ends = 'Ends in …${invite.lastFour}';
    return switch (invite.statusAt(now)) {
      InviteStatus.active =>
        '$ends · expires in ${durationLabel(invite.expiresAt.difference(now))}',
      InviteStatus.used =>
        'Used by ${invite.usedByName ?? 'someone'}'
            '${invite.usedAt == null ? '' : ' · ${timeAgo(invite.usedAt!, now: now)}'}',
      InviteStatus.expired => '$ends · ${shortDate(invite.expiresAt)}',
      InviteStatus.revoked || InviteStatus.unknown => ends,
    };
  }

  // (label, background, text color)
  (String, Color, Color) get _chip => switch (invite.statusAt(now)) {
    InviteStatus.active => (
      AppConstants.unused,
      const Color(0xFFDCFCE7),
      const Color(0xFF2F7A57),
    ),
    InviteStatus.used => (
      AppConstants.used,
      const Color(0xFFEEF2FF),
      const Color(0xFF4338CA),
    ),
    InviteStatus.revoked => (
      AppConstants.revoked,
      const Color(0xFFFEE2E2),
      AppColors.danger,
    ),
    InviteStatus.expired || InviteStatus.unknown => (
      AppConstants.expired,
      const Color(0xFFF1F5F9),
      const Color(0xFF475569),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final (label, background, foreground) = _chip;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, onRevoke == null ? 20 : 8, 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  invite.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111729),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: foreground,
              ),
            ),
          ),
          if (onRevoke != null)
            TextButton(
              onPressed: onRevoke,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.danger,
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text(AppConstants.revoke),
            ),
        ],
      ),
    );
  }
}
