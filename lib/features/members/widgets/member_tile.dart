import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/theme/app_palette.dart';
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
      padding: EdgeInsets.fromLTRB(16, 10, actions.isEmpty ? 16 : 6, 10),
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
            child: Text.rich(
              TextSpan(
                text: member.name,
                children: [
                  if (isYou)
                    TextSpan(
                      text: ' ${AppConstants.youTag}',
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        color: context.palette.textMuted,
                      ),
                    ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: context.palette.textPrimary,
              ),
            ),
          ),
          if (member.isAdmin) ...[
            const SizedBox(width: 8),
            RoleChip(role: member.role, status: SpaceStatus.verified),
          ],
          if (actions.isNotEmpty)
            PopupMenuButton<MemberAction>(
              // 40px touch target.
              iconSize: 20,
              constraints: const BoxConstraints(minWidth: 160),
              style: IconButton.styleFrom(
                minimumSize: const Size(40, 40),
                fixedSize: const Size(40, 40),
              ),
              icon: Icon(
                LucideIcons.ellipsis,
                color: context.palette.textMuted,
              ),
              onSelected: onAction,
              itemBuilder: (_) => [
                for (final action in actions)
                  PopupMenuItem(
                    value: action,
                    child: Text(
                      _label(action),
                      style: action == MemberAction.remove
                          ? TextStyle(color: context.palette.danger)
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
