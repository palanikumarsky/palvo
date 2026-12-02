import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/theme/app_palette.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/core/theme/app_colors.dart';
import 'package:palvo/core/theme/avatar_colors.dart';
import 'package:palvo/core/utils/time_ago.dart';
import 'package:palvo/core/widgets/dashed_border.dart';
import 'package:palvo/core/widgets/status_pill.dart';
import 'package:palvo/features/channel/models/channel_message.dart';

class MessageTile extends StatelessWidget {
  final ChannelMessage message;
  final VoidCallback? onOpenThread;

  /// E.g. to offer "Reply in thread".
  final VoidCallback? onLongPress;

  /// Whether to show the reply count under the message. Off at the top of
  /// its own thread.
  final bool showThread;

  /// Highlights the row with an indigo tint and a NEW tag, e.g. the newest
  /// unread reply in a thread.
  final bool isNew;

  /// Whether to show the avatar, name and time. Off for a message that
  /// follows one from the same author in the same minute, so it sits
  /// under that header, aligned with its text.
  final bool showHeader;

  const MessageTile({
    super.key,
    required this.message,
    this.onOpenThread,
    this.onLongPress,
    this.showThread = true,
    this.isNew = false,
    this.showHeader = true,
  });

  static const _avatarRadius = 18.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final row = Padding(
      padding: showHeader
          ? const EdgeInsets.symmetric(horizontal: 12, vertical: 8)
          : const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Opacity(
        opacity: message.pending ? 0.6 : 1,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showHeader)
              CircleAvatar(
                radius: _avatarRadius,
                backgroundColor: message.authorColor,
                child: Text(
                  message.authorInitial,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              )
            else
              const SizedBox(width: _avatarRadius * 2),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showHeader) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            message.authorName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          message.pending
                              ? AppConstants.sending
                              : clockTime(message.sentAt),
                          style: TextStyle(
                            fontSize: 12,
                            color: palette.textMuted,
                          ),
                        ),
                        if (isNew) ...[
                          const SizedBox(width: 8),
                          const StatusPill(
                            label: 'NEW',
                            tone: PillTone.indigo,
                            solid: true,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                  ],
                  if (message.deleted)
                    DashedBorder(
                      color: palette.border,
                      radius: 10,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        child: Text(
                          AppConstants.messageWasDeleted,
                          style: TextStyle(
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                            color: palette.textMuted,
                          ),
                        ),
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
                                fontSize: 12,
                                color: palette.textMuted,
                              ),
                            ),
                        ],
                      ),
                      style: TextStyle(
                        fontSize: 15,
                        height: 22 / 15,
                        color: palette.textPrimary,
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
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Material(
        color: isNew ? palette.primarySoft : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onLongPress: onLongPress, child: row),
      ),
    );
  }
}

/// "3 replies · Last 8:31 AM" with the repliers' avatars stacked, on an
/// indigo tint.
class _ThreadChip extends StatelessWidget {
  final ChannelMessage message;
  final VoidCallback? onTap;

  const _ThreadChip({required this.message, this.onTap});

  static const _avatarSize = 20.0;
  static const _overlap = 6.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final ids = message.replyAuthorIds.take(3).toList();
    final names = message.replyAuthorNames;
    final count = message.replyCount;
    final lastReply = message.lastReplyAt;

    return Material(
      color: palette.primarySoft,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 5, 12, 5),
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
                                color: palette.primarySoft,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              i < names.length ? initialOf(names[i]) : '?',
                              style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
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
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: palette.accent,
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
                    style: TextStyle(fontSize: 12, color: palette.textMuted),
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
