import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/theme/app_palette.dart';

/// Raised card with the user's avatar, name and email.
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
    this.avatarSize = 64,
    this.onTap,
  });

  String get _initial =>
      name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final radius = BorderRadius.circular(24);
    final isLight = Theme.of(context).brightness == Brightness.light;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        // Soft shadow in light mode only.
        boxShadow: isLight
            ? const [
                BoxShadow(
                  color: Color(0x0D111827),
                  blurRadius: 20,
                  offset: Offset(0, 6),
                ),
              ]
            : null,
      ),
      // A Material so the ink splash paints on the card.
      child: Material(
        color: palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: palette.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                // Avatar inside a 2px ring, with a 4px card-coloured gap.
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: palette.mint, width: 2),
                  ),
                  child: CircleAvatar(
                    radius: avatarSize / 2,
                    backgroundColor: avatarColor,
                    child: Text(
                      _initial,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: avatarSize * 26 / 64,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),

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
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                          color: palette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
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
    );
  }
}
