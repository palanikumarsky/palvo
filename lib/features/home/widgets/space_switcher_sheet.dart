import 'package:flutter/material.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_colors.dart';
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
      backgroundColor: Colors.transparent,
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
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(32),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      AppConstants.switchSpace,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111729),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Color(0xFF111729)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              for (final space in spaces)
                _SpaceRow(
                  space: space,
                  selected: space.id == current.id,
                  unreadCount: unreadCounts[space.id] ?? 0,
                  onTap: () => Navigator.of(context).pop(space),
                ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFE5E7EB),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: _ActionButton(
                      icon: Icons.link,
                      label: AppConstants.joinWithCode,
                      onPressed: onJoinWithCode,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _ActionButton(
                      icon: Icons.add,
                      label: AppConstants.newSpace,
                      onPressed: onNewSpace,
                    ),
                  ),
                ],
              ),
            ],
          ),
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

  Widget? get _trailing {
    if (_pending) return RoleChip(role: space.role, status: space.status);
    if (selected) return const Icon(Icons.check, color: AppColors.primary);
    if (unreadCount > 0) return UnreadBadge(count: unreadCount);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final trailing = _trailing;

    return Material(
      color: selected ? const Color(0xFFEEF0FC) : Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // A pending membership can't be opened until it's approved.
        onTap: _pending ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Opacity(
            opacity: _pending ? 0.6 : 1,
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: space.color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    space.initial,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        space.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111729),
                        ),
                      ),
                      Text(
                        _subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 12), trailing],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  const _ActionButton({
    required this.icon,
    required this.label,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF111729),
        iconColor: AppColors.primary,
        minimumSize: const Size.fromHeight(56),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      icon: Icon(icon, size: 22),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}
