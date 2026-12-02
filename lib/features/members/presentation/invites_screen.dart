import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/widgets/custom_button.dart';
import 'package:palvo/core/widgets/page_header.dart';
import 'package:palvo/core/widgets/status_pill.dart';
import 'package:palvo/core/constants/app_constants.dart';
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
            style: TextButton.styleFrom(
              foregroundColor: context.palette.danger,
            ),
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
          style: TextStyle(fontSize: 15, color: context.palette.textMuted),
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
      backgroundColor: context.palette.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            PageHeader(
              title: AppConstants.invites,
              subtitle: '${widget.space.name} · ${AppConstants.singleUseCodes}',
              trailing: CustomButton.primary(
                icon: LucideIcons.plus,
                label: AppConstants.newItem,
                height: 44,
                expand: false,
                onPressed: _newCode,
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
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
            ),
          ],
        ),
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

  (String, PillTone) get _pill => switch (invite.statusAt(now)) {
    InviteStatus.active => (AppConstants.unused, PillTone.mint),
    InviteStatus.used => (AppConstants.used, PillTone.indigo),
    InviteStatus.revoked => (AppConstants.revoked, PillTone.red),
    InviteStatus.expired ||
    InviteStatus.unknown => (AppConstants.expired, PillTone.neutral),
  };

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final (label, tone) = _pill;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 12, onRevoke == null ? 16 : 4, 12),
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
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.5, color: palette.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusPill(label: label, tone: tone),
          if (onRevoke != null)
            TextButton(
              onPressed: onRevoke,
              style: TextButton.styleFrom(
                foregroundColor: palette.danger,
                minimumSize: const Size(44, 44),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                textStyle: const TextStyle(
                  fontSize: 13.5,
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
