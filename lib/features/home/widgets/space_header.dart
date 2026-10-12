import 'package:flutter/material.dart';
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
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onSwitchSpace,
              borderRadius: BorderRadius.circular(12),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: space.color,
                      borderRadius: BorderRadius.circular(10),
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
                  const SizedBox(width: 12),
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
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF111729),
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.keyboard_arrow_down,
                              color: Color(0xFF475569),
                            ),
                          ],
                        ),
                        Text(
                          _subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: onMembersTap,
            icon: Badge(
              isLabelVisible: pendingMemberCount > 0,
              label: Text('$pendingMemberCount'),
              backgroundColor: const Color(0xFFB45A1F),
              child: const Icon(Icons.people_outline, color: Color(0xFF111729)),
            ),
          ),
        ],
      ),
    );
  }
}
