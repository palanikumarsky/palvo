import 'package:flutter/material.dart';
import 'package:palvo/constants.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/features/profile/models/space.dart';

class SpaceTile extends StatelessWidget {
  final Space space;
  final VoidCallback? onTap;

  const SpaceTile({super.key, required this.space, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: space.color,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                space.initial,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                space.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF111729),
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

class RoleChip extends StatelessWidget {
  final SpaceRole role;
  final SpaceStatus status;

  const RoleChip({super.key, required this.role, required this.status});

  // (label, background, text color). A pending membership shows as Pending
  // regardless of role.
  (String, Color, Color) get _style => switch ((status, role)) {
    (SpaceStatus.pending, _) => (
      AppConstants.rolePending,
      const Color(0xFFFEF3C7),
      const Color(0xFF92400E),
    ),
    (_, SpaceRole.owner) => (
      AppConstants.roleOwner,
      const Color(0xFFEEF2FF),
      const Color(0xFF4338CA),
    ),
    (_, SpaceRole.admin) => (
      AppConstants.roleAdmin,
      const Color(0xFFEEF2FF),
      const Color(0xFF4338CA),
    ),
    (_, SpaceRole.member || SpaceRole.unknown) => (
      AppConstants.roleMember,
      const Color(0xFFF1F5F9),
      const Color(0xFF475569),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final (label, background, foreground) = _style;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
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
    );
  }
}
