import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_colors.dart';
import 'package:palvo/features/profile/models/space.dart';

/// Current space with a switcher chevron, plus the members button.
class SpaceHeader extends StatelessWidget {
  final Space space;
  final int pendingMemberCount;
  final VoidCallback? onSwitchSpace;
  final VoidCallback? onMembersTap;

  const SpaceHeader({
    super.key,
    required this.space,
    this.pendingMemberCount = 0,
    this.onSwitchSpace,
    this.onMembersTap,
  });

  String get _subtitle {
    final type = space.typeLabel;
    final role = switch (space.role) {
      SpaceRole.owner => AppConstants.youreOwner,
      SpaceRole.admin => AppConstants.youreAdmin,
      SpaceRole.member || SpaceRole.unknown => AppConstants.youreMember,
    };
    return type.isEmpty ? role : '$type · $role';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onSwitchSpace,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: space.color,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        space.initial,
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  space.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                    color: palette.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                LucideIcons.chevronDown,
                                size: 20,
                                color: palette.textSecondary,
                              ),
                            ],
                          ),
                          Text(
                            _subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              color: palette.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          _MembersButton(count: pendingMemberCount, onTap: onMembersTap),
        ],
      ),
    );
  }
}

class _MembersButton extends StatelessWidget {
  final int count;
  final VoidCallback? onTap;

  const _MembersButton({required this.count, this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Badge(
      isLabelVisible: count > 0,
      label: Text(count > 99 ? '99+' : '$count'),
      // Amber: pending requests need attention, unlike unread chat.
      backgroundColor: context.palette.amber,
      textColor: Colors.white,
      textStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
      offset: const Offset(-2, -6),
      child: Material(
        color: palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: palette.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              LucideIcons.users,
              size: 20,
              color: palette.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
