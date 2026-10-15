import 'package:flutter/material.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_colors.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/features/channel/models/channel_message.dart';
import 'package:palvo/features/home/widgets/direct_message_tile.dart';
import 'package:palvo/features/home/widgets/unread_badge.dart';
import 'package:palvo/features/threads/models/thread.dart';

/// A followed thread: where it is, the message it hangs off and its last
/// couple of replies.
class ThreadTile extends StatelessWidget {
  final ThreadSummary thread;

  /// "# night-shift", or a DM's name.
  final String conversationLabel;
  final VoidCallback? onTap;

  const ThreadTile({
    super.key,
    required this.thread,
    required this.conversationLabel,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final parent = thread.parent;
    final unread = thread.unreadReplies > 0;
    final count = parent.replyCount;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    conversationLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: context.palette.textMuted,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  DirectMessageTile.formatTime(thread.lastActivityAt),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: unread ? FontWeight.w700 : FontWeight.w400,
                    color: unread
                        ? context.palette.primary
                        : context.palette.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Avatar(message: parent, radius: 18),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        parent.authorName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: context.palette.textPrimary,
                        ),
                      ),
                      Text(
                        parent.deleted
                            ? AppConstants.messageWasDeleted
                            : parent.text ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.4,
                          fontStyle: parent.deleted ? FontStyle.italic : null,
                          color: parent.deleted
                              ? context.palette.textMuted
                              : context.palette.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (unread) ...[
                  const SizedBox(width: 12),
                  UnreadBadge(count: thread.unreadReplies),
                ],
              ],
            ),
            if (thread.latestReplies.isNotEmpty)
              Padding(
                // Lines up with the parent's text.
                padding: const EdgeInsets.only(left: 48, top: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final reply in thread.latestReplies)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            _Avatar(message: reply, radius: 11),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: '${reply.authorName}  ',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    TextSpan(text: reply.text ?? ''),
                                  ],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: unread
                                      ? context.palette.textPrimary
                                      : context.palette.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Text(
                      '$count ${count == 1 ? AppConstants.reply : AppConstants.replies}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: context.palette.primary,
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

class _Avatar extends StatelessWidget {
  final ChannelMessage message;
  final double radius;

  const _Avatar({required this.message, required this.radius});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: message.authorColor,
      child: Text(
        message.authorInitial,
        style: TextStyle(
          color: AppColors.white,
          fontSize: radius * 0.8,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
