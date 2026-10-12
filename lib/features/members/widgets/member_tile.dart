import 'package:flutter/material.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_colors.dart';
import 'package:palvo/features/members/models/space_member.dart';
import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/features/profile/widgets/space_tile.dart';

enum MemberAction { message, makeAdmin, removeAdmin, remove }

class MemberTile extends StatelessWidget {
  final SpaceMember member;
  final bool isYou;

  /// Actions offered in the "…" menu; no menu when empty.
  final List<MemberAction> actions;
  final ValueChanged<MemberAction>? onAction;

  const MemberTile({
    super.key,
    required this.member,
    this.isYou = false,
    this.actions = const [],
    this.onAction,
  });

  static String _label(MemberAction action) => switch (action) {
    MemberAction.message => AppConstants.message,
    MemberAction.makeAdmin => AppConstants.makeAdmin,
    MemberAction.removeAdmin => AppConstants.removeAdmin,
    MemberAction.remove => AppConstants.removeFromSpace,
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, actions.isEmpty ? 20 : 8, 14),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: member.color,
            child: Text(
              member.initial,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text.rich(
              TextSpan(
                text: member.name,
                children: [
                  if (isYou)
                    const TextSpan(
                      text: ' ${AppConstants.youTag}',
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF64748B),
                      ),
                    ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111729),
              ),
            ),
          ),
          if (member.isAdmin) ...[
            const SizedBox(width: 8),
            RoleChip(role: member.role, status: SpaceStatus.verified),
          ],
          if (actions.isNotEmpty)
            PopupMenuButton<MemberAction>(
              icon: const Icon(Icons.more_horiz, color: Color(0xFF111729)),
              onSelected: onAction,
              itemBuilder: (_) => [
                for (final action in actions)
                  PopupMenuItem(
                    value: action,
                    child: Text(
                      _label(action),
                      style: action == MemberAction.remove
                          ? const TextStyle(color: AppColors.danger)
                          : null,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
