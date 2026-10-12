import 'package:flutter/material.dart';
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
    final preview = message.lastMessageFromMe
        ? '${AppConstants.you}: ${message.lastMessage}'
        : message.lastMessage;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: message.color,
              child: Text(
                message.initial,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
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
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111729),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    preview,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Color(0xFF475569),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatTime(message.lastMessageAt),
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 6),
                if (unread)
                  UnreadBadge(count: message.unreadCount)
                else
                  const SizedBox(height: 24),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
