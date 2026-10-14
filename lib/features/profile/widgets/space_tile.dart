import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_text_styles.dart';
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
              child: Text(space.initial, style: TextStyles.whiteBold20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                space.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyles.blackRegular16,
                // style: TextStyle(
                //   fontSize: 17,
                //   fontWeight: FontWeight.w500,
                //   color: context.palette.textPrimary,
                // ),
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
  (String, Color, Color) _style(BuildContext context) =>
      switch ((status, role)) {
        (SpaceStatus.pending, _) => (
          AppConstants.rolePending,
          context.palette.warningSoft,
          context.palette.warning,
        ),
        (_, SpaceRole.owner) => (
          AppConstants.roleOwner,
          context.palette.primarySoft,
          context.palette.onPrimarySoft,
        ),
        (_, SpaceRole.admin) => (
          AppConstants.roleAdmin,
          context.palette.primarySoft,
          context.palette.onPrimarySoft,
        ),
        (_, SpaceRole.member || SpaceRole.unknown) => (
          AppConstants.roleMember,
          context.palette.surfaceMuted,
          context.palette.textSecondary,
        ),
      };

  @override
  Widget build(BuildContext context) {
    final (label, background, foreground) = _style(context);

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
