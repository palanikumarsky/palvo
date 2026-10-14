import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_palette.dart';

class ProfileHeader extends StatelessWidget {
  final String name;
  final String email;
  final Color avatarColor;
  final double avatarSize;
  final VoidCallback? onTap;

  const ProfileHeader({
    super.key,
    required this.name,
    required this.email,
    this.avatarColor = const Color(0xFF2D679D),
    this.avatarSize = 56,
    this.onTap,
  });

  String get _initial =>
      name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: avatarSize / 2,
              backgroundColor: avatarColor,
              child: Text(
                _initial,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: avatarSize * 0.4,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Name + email
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: context.palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      color: context.palette.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
