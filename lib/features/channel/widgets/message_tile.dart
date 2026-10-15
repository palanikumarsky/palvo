import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_colors.dart';
import 'package:palvo/core/theme/avatar_colors.dart';
import 'package:palvo/core/utils/time_ago.dart';
import 'package:palvo/features/channel/models/channel_message.dart';

class MessageTile extends StatelessWidget {
  final ChannelMessage message;
  final VoidCallback? onOpenThread;

  /// E.g. to offer "Reply in thread".
  final VoidCallback? onLongPress;

  /// Whether to show the reply count under the message. Off at the top of
  /// its own thread.
  final bool showThread;

  const MessageTile({
    super.key,
    required this.message,
    this.onOpenThread,
    this.onLongPress,
    this.showThread = true,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Opacity(
          opacity: message.pending ? 0.6 : 1,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: message.authorColor,
                child: Text(
                  message.authorInitial,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Flexible(
                          child: Text(
                            message.authorName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: context.palette.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          message.pending
                              ? AppConstants.sending
                              : clockTime(message.sentAt),
                          style: TextStyle(
                            fontSize: 13,
                            color: context.palette.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    if (message.deleted)
                      Text(
                        AppConstants.messageWasDeleted,
                        style: TextStyle(
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                          color: context.palette.textMuted,
                        ),
                      )
                    else
                      Text.rich(
                        TextSpan(
                          text: message.text ?? '',
                          children: [
                            if (message.edited)
                              TextSpan(
                                text: ' ${AppConstants.edited}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: context.palette.textMuted,
                                ),
                              ),
                          ],
                        ),
                        style: TextStyle(
                          fontSize: 17,
                          height: 1.4,
                          color: context.palette.textPrimary,
                        ),
                      ),
                    if (showThread &&
                        message.replyCount > 0 &&
                        !message.deleted) ...[
                      const SizedBox(height: 8),
                      _ThreadChip(message: message, onTap: onOpenThread),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "3 replies · Last 8:31 AM" with the repliers' avatars stacked.
class _ThreadChip extends StatelessWidget {
  final ChannelMessage message;
  final VoidCallback? onTap;

  const _ThreadChip({required this.message, this.onTap});

  static const _avatarSize = 22.0;
  static const _overlap = 7.0;

  @override
  Widget build(BuildContext context) {
    final ids = message.replyAuthorIds.take(3).toList();
    final names = message.replyAuthorNames;
    final count = message.replyCount;
    final lastReply = message.lastReplyAt;

    return Material(
      color: context.palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: context.palette.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (ids.isNotEmpty) ...[
                SizedBox(
                  width:
                      _avatarSize + (ids.length - 1) * (_avatarSize - _overlap),
                  height: _avatarSize,
                  child: Stack(
                    children: [
                      for (var i = 0; i < ids.length; i++)
                        Positioned(
                          left: i * (_avatarSize - _overlap),
                          child: Container(
                            width: _avatarSize,
                            height: _avatarSize,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: avatarColorFor(ids[i]),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: context.palette.surface,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              i < names.length ? initialOf(names[i]) : '?',
                              style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Text(
                '$count ${count == 1 ? AppConstants.reply : AppConstants.replies}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: context.palette.primary,
                ),
              ),
              if (lastReply != null) ...[
                const SizedBox(width: 8),
                // Gives way first on narrow screens or large text.
                Flexible(
                  child: Text(
                    '${AppConstants.last} ${clockTime(lastReply)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: context.palette.textMuted,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
