import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/features/home/models/channel.dart';
import 'package:palvo/features/home/widgets/unread_badge.dart';

class ChannelTile extends StatelessWidget {
  final Channel channel;
  final VoidCallback? onTap;

  const ChannelTile({super.key, required this.channel, this.onTap});

  IconData get _icon => channel.isPrivate
      ? Icons.lock_outline
      : channel.adminsOnlyPost
      ? Icons.campaign_outlined
      : Icons.tag;

  @override
  Widget build(BuildContext context) {
    final unread = channel.unreadCount > 0;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Row(
          children: [
            Icon(_icon, size: 22, color: context.palette.textSecondary),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                channel.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: unread ? FontWeight.w700 : FontWeight.w400,
                  color: context.palette.textPrimary,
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
