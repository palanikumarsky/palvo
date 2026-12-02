import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_colors.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/widgets/app_card.dart';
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
    final palette = context.palette;
    final parent = thread.parent;
    final unread = thread.unreadReplies > 0;
    final count = parent.replyCount;
    final footer = [
      '$count ${count == 1 ? AppConstants.reply : AppConstants.replies}',
      '${AppConstants.last.toLowerCase()} ${DirectMessageTile.formatTime(thread.lastActivityAt)}',
      if (!unread) AppConstants.allRead,
    ].join(' · ');

    // Fully read threads sit flat so unread ones stand out.
    return AppCard(
      elevated: unread,
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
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
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: palette.textMuted,
                  ),
                ),
              ),
              if (unread) ...[
                const SizedBox(width: 12),
                UnreadBadge(count: thread.unreadReplies),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${parent.authorName} ',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                TextSpan(
                  text: parent.deleted
                      ? AppConstants.messageWasDeleted
                      : parent.text ?? '',
                  style: TextStyle(
                    fontStyle: parent.deleted ? FontStyle.italic : null,
                    color: parent.deleted ? palette.textMuted : null,
                  ),
                ),
              ],
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14.5,
              height: 1.45,
              color: palette.textPrimary,
            ),
          ),
          if (thread.latestReplies.isNotEmpty) ...[
            const SizedBox(height: 10),
            // The latest replies, grouped in a tinted block.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
              decoration: BoxDecoration(
                color: palette.surfaceMuted,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  for (final reply in thread.latestReplies)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          _Avatar(message: reply, radius: 9),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: '${_firstName(reply.authorName)} ',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  TextSpan(text: reply.text ?? ''),
                                ],
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.4,
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            footer,
            style: TextStyle(fontSize: 12, color: palette.textMuted),
          ),
        ],
      ),
    );
  }

  static String _firstName(String name) => name.trim().split(' ').first;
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
          fontSize: radius * 0.9,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
