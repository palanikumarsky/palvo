import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_colors.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/widgets/status_pill.dart';
import 'package:palvo/features/profile/models/space.dart';

/// Rounded square in the space's colour with its initial.
class SpaceAvatar extends StatelessWidget {
  final Space space;
  final double size;

  /// Faded, for a pending space that can't be opened yet.
  final bool muted;

  const SpaceAvatar({
    super.key,
    required this.space,
    this.size = 44,
    this.muted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: muted ? 0.55 : 1,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: space.color,
          borderRadius: BorderRadius.circular(size * 0.28),
        ),
        child: Text(
          space.initial,
          style: TextStyle(
            color: AppColors.white,
            fontSize: size * 0.4,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class SpaceTile extends StatelessWidget {
  final Space space;
  final VoidCallback? onTap;

  const SpaceTile({super.key, required this.space, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            SpaceAvatar(space: space, size: 40),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                space.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: context.palette.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            RoleChip(role: space.role, status: space.status),
          ],
        ),
      ),
    );
  }
}

/// Role pill: Owner in mint, Admin in indigo, Member neutral. A pending
/// membership shows as an amber Pending regardless of role.
class RoleChip extends StatelessWidget {
  final SpaceRole role;
  final SpaceStatus status;

  const RoleChip({super.key, required this.role, required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, tone) = switch ((status, role)) {
      (SpaceStatus.pending, _) => (AppConstants.rolePending, PillTone.amber),
      (_, SpaceRole.owner) => (AppConstants.roleOwner, PillTone.mint),
      (_, SpaceRole.admin) => (AppConstants.roleAdmin, PillTone.indigo),
      (_, SpaceRole.member || SpaceRole.unknown) => (
        AppConstants.roleMember,
        PillTone.neutral,
      ),
    };
    return StatusPill(label: label, tone: tone);
  }
}
