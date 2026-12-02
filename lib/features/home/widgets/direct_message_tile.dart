import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_colors.dart';
import 'package:palvo/core/utils/time_ago.dart';
import 'package:palvo/features/home/models/direct_message.dart';
import 'package:palvo/features/home/widgets/unread_badge.dart';

class DirectMessageTile extends StatelessWidget {
  final DirectMessage message;
  final VoidCallback? onTap;

  const DirectMessageTile({super.key, required this.message, this.onTap});

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  /// Time today, weekday within the last week, otherwise day and month.
  static String formatTime(DateTime time, {DateTime? now}) {
    time = time.toLocal(); // API times are UTC
    now ??= DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(time.year, time.month, time.day);
    final daysAgo = today.difference(day).inDays;

    if (daysAgo <= 0) {
      return '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
    }
    if (daysAgo < 7) return _weekdays[time.weekday - 1];
    return shortDate(time);
  }

  @override
  Widget build(BuildContext context) {
    final unread = message.unreadCount > 0;
    final sentAt = message.lastMessageAt;
    final deleted = message.lastMessageDeleted;
    final text = !message.hasMessages
        ? AppConstants.noMessagesYet
        : deleted
        ? AppConstants.messageDeleted
        : message.lastMessage ?? '';
    final preview = message.lastMessageFromMe && message.hasMessages
        ? '${AppConstants.you}: $text'
        : text;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: message.color,
              child: Text(
                message.initial,
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: unread ? FontWeight.w800 : FontWeight.w600,
                      color: context.palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    preview,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: unread ? FontWeight.w600 : FontWeight.w400,
                      fontStyle: deleted ? FontStyle.italic : null,
                      // Unread previews read darker, like the name.
                      color: unread
                          ? context.palette.textPrimary
                          : context.palette.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (sentAt != null)
                  Text(
                    formatTime(sentAt),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: unread ? FontWeight.w800 : FontWeight.w500,
                      color: unread
                          ? context.palette.accent
                          : context.palette.textMuted,
                    ),
                  ),
                const SizedBox(height: 6),
                if (unread)
                  UnreadBadge(count: message.unreadCount)
                else
                  const SizedBox(height: 22),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
