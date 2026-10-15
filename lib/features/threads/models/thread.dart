import 'package:equatable/equatable.dart';
import 'package:palvo/features/channel/models/channel_message.dart';

/// A thread: the message it hangs off and all of its replies.
class ThreadPage {
  /// The thread's top-level message. Its thread stays when it's deleted.
  final ChannelMessage parent;

  /// Oldest first. Deleted replies are kept, with no text.
  final List<ChannelMessage> replies;

  const ThreadPage({required this.parent, required this.replies});
}

/// The current user's state in one thread.
class ThreadFollowState extends Equatable {
  /// Following means new replies count as unread and the thread is listed
  /// in the Threads tab. Replying follows a thread.
  final bool following;

  /// Replies from others the user hasn't read yet.
  final int unreadReplies;

  const ThreadFollowState({required this.following, this.unreadReplies = 0});

  @override
  List<Object?> get props => [following, unreadReplies];
}

/// A followed thread in the Threads tab.
class ThreadSummary extends Equatable {
  final String spaceId;
  final String channelId;
  final String channelName;

  /// The thread is in a DM. [channelName] is then the API's internal name,
  /// so show the DM's name instead.
  final bool isDirect;

  final ChannelMessage parent;

  /// The last couple of replies that aren't deleted, oldest first.
  final List<ChannelMessage> latestReplies;
  final int unreadReplies;

  const ThreadSummary({
    required this.spaceId,
    required this.channelId,
    required this.channelName,
    this.isDirect = false,
    required this.parent,
    this.latestReplies = const [],
    this.unreadReplies = 0,
  });

  /// When the newest reply came, falling back to the parent's time.
  DateTime get lastActivityAt => parent.lastReplyAt ?? parent.sentAt;

  /// Most recent reply first.
  static int byRecent(ThreadSummary a, ThreadSummary b) =>
      b.lastActivityAt.compareTo(a.lastActivityAt);

  @override
  List<Object?> get props => [
    spaceId,
    channelId,
    channelName,
    isDirect,
    parent,
    latestReplies,
    unreadReplies,
  ];
}
