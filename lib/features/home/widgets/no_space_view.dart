import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/widgets/app_card.dart';
import 'package:palvo/core/widgets/custom_button.dart';
import 'package:palvo/core/widgets/icon_tile.dart';
import 'package:palvo/core/widgets/page_header.dart';
import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/features/profile/widgets/profile_section.dart';
import 'package:palvo/features/profile/widgets/space_tile.dart';

/// Shown when there's no verified space to open: a new user, or one whose
/// requests are all still pending.
class NoSpaceView extends StatelessWidget {
  /// All the user's spaces; the pending ones are listed.
  final List<Space> spaces;
  final VoidCallback onJoin;
  final VoidCallback onCreate;

  const NoSpaceView({
    super.key,
    required this.spaces,
    required this.onJoin,
    required this.onCreate,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final pending = spaces
        .where((s) => s.status == SpaceStatus.pending)
        .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 24),
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 20),
          child: Headline(AppConstants.spaces, size: 32),
        ),
        AppCard(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          child: Column(
            children: [
              IconTile(
                icon: LucideIcons.house,
                size: 52,
                background: palette.primarySoft,
                foreground: palette.accent,
              ),
              const SizedBox(height: 16),
              Text(
                AppConstants.noSpaceYet,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                AppConstants.noSpaceYetBody,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: palette.textMuted,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: CustomButton.primary(
                      icon: LucideIcons.link,
                      label: AppConstants.joinWithCode,
                      height: 48,
                      onPressed: onJoin,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CustomButton(
                      icon: LucideIcons.plus,
                      label: AppConstants.newSpace,
                      height: 48,
                      onPressed: onCreate,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (pending.isNotEmpty) ...[
          const SizedBox(height: 28),
          const SectionLabel(AppConstants.waitingForApproval),
          for (final space in pending) ...[
            AppCard(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    SpaceAvatar(space: space, size: 44),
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
                              color: palette.textPrimary,
                            ),
                          ),
                          Text(
                            AppConstants.waitingForAdmin,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: palette.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    RoleChip(role: space.role, status: space.status),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }
}
