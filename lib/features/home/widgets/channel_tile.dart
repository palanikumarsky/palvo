import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/features/home/models/channel.dart';
import 'package:palvo/features/home/widgets/unread_badge.dart';

class ChannelTile extends StatelessWidget {
  final Channel channel;
  final VoidCallback? onTap;

  const ChannelTile({super.key, required this.channel, this.onTap});

  IconData get _icon => channel.isPrivate
      ? LucideIcons.lock
      : channel.adminsOnlyPost
      ? LucideIcons.megaphone
      : LucideIcons.hash;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final unread = channel.unreadCount > 0;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        child: Row(
          children: [
            // Unread channels darken the icon along with the name.
            Icon(
              _icon,
              size: 18,
              color: unread ? palette.textPrimary : palette.textMuted,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                channel.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: unread ? FontWeight.w800 : FontWeight.w500,
                  color: unread ? palette.textPrimary : palette.textSecondary,
                ),
              ),
            ),
            if (unread) UnreadBadge(count: channel.unreadCount),
          ],
        ),
      ),
    );
  }
}
