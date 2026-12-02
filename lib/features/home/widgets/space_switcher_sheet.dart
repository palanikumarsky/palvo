import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/widgets/custom_button.dart';
import 'package:palvo/core/widgets/dashed_border.dart';
import 'package:palvo/core/widgets/sheet_title.dart';
import 'package:palvo/features/home/widgets/unread_badge.dart';
import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/features/profile/widgets/space_tile.dart';

/// Floating bottom sheet listing the user's spaces. Pops with the picked
/// [Space], or null when dismissed.
class SpaceSwitcherSheet extends StatelessWidget {
  final List<Space> spaces;
  final Space current;
  final Map<String, int> unreadCounts;
  final VoidCallback? onJoinWithCode;
  final VoidCallback? onNewSpace;

  const SpaceSwitcherSheet({
    super.key,
    required this.spaces,
    required this.current,
    this.unreadCounts = const {},
    this.onJoinWithCode,
    this.onNewSpace,
  });

  static Future<Space?> show(
    BuildContext context, {
    required List<Space> spaces,
    required Space current,
    Map<String, int> unreadCounts = const {},
    VoidCallback? onJoinWithCode,
    VoidCallback? onNewSpace,
  }) {
    return showModalBottomSheet<Space>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => SpaceSwitcherSheet(
        spaces: spaces,
        current: current,
        unreadCounts: unreadCounts,
        onJoinWithCode: onJoinWithCode,
        onNewSpace: onNewSpace,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetTitle(AppConstants.switchSpace),
            const SizedBox(height: 12),
            for (final space in spaces) ...[
              _SpaceRow(
                space: space,
                selected: space.id == current.id,
                unreadCount: unreadCounts[space.id] ?? 0,
                onTap: () => Navigator.of(context).pop(space),
              ),
              const SizedBox(height: 8),
            ],
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 16),
              child: Divider(height: 1, thickness: 1, color: palette.divider),
            ),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    icon: LucideIcons.link,
                    label: AppConstants.joinWithCode,
                    height: 48,
                    onPressed: onJoinWithCode,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CustomButton(
                    icon: LucideIcons.plus,
                    label: AppConstants.newSpace,
                    height: 48,
                    onPressed: onNewSpace,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SpaceRow extends StatelessWidget {
  final Space space;
  final bool selected;
  final int unreadCount;
  final VoidCallback onTap;

  const _SpaceRow({
    required this.space,
    required this.selected,
    required this.unreadCount,
    required this.onTap,
  });

  bool get _pending => space.status == SpaceStatus.pending;

  String get _subtitle {
    if (_pending) return AppConstants.waitingForAdmin;
    final role = switch (space.role) {
      SpaceRole.owner => AppConstants.roleOwner,
      SpaceRole.admin => AppConstants.roleAdmin,
      SpaceRole.member || SpaceRole.unknown => AppConstants.roleMember,
    };
    // The current space shows its count inline; others get a badge.
    return selected && unreadCount > 0
        ? '$role · $unreadCount ${AppConstants.unread}'
        : role;
  }

  Widget? _trailing(AppPalette palette) {
    if (_pending) return RoleChip(role: space.role, status: space.status);
    if (selected) {
      return Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: palette.primary,
          shape: BoxShape.circle,
        ),
        child: const Icon(LucideIcons.check, size: 14, color: Colors.white),
      );
    }
    if (unreadCount > 0) return UnreadBadge(count: unreadCount);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final trailing = _trailing(palette);
    final radius = BorderRadius.circular(16);

    final Widget row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          SpaceAvatar(space: space, size: 44, muted: _pending),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  space.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _pending ? palette.textMuted : palette.textPrimary,
                  ),
                ),
                Text(
                  _subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.5, color: palette.textMuted),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 12), trailing],
        ],
      ),
    );

    // A pending membership is dashed and can't be opened until approved.
    if (_pending) {
      return DashedBorder(color: palette.border, child: row);
    }

    return Material(
      color: selected ? palette.primarySoft : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: selected ? palette.primary : Colors.transparent,
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: row),
    );
  }
}
