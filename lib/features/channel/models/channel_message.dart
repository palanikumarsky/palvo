import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/theme/avatar_colors.dart';
import 'package:palvo/core/utils/time_ago.dart';

/// A message in a channel.
class ChannelMessage extends Equatable {
  final String id;
  final String authorId;
  final String authorName;

  /// Null once the message is deleted.
  final String? text;
  final DateTime sentAt;
  final bool edited;
  final bool deleted;

  /// Set on thread replies: the id of the message they reply to.
  final String? parentId;

  /// The API's change sequence: increases, and is bumped again on every edit
  /// or delete. Thread read markers are kept in it. 0 when unknown.
  final int seq;

  /// Thread summary: how many replies, when the last one came, and who
  /// replied (most recent first, a few at most).
  final int replyCount;
  final DateTime? lastReplyAt;
  final List<String> replyAuthorIds;
  final List<String> replyAuthorNames;

  /// Sent from this device and not yet confirmed by the server.
  final bool pending;

  const ChannelMessage({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.text,
    required this.sentAt,
    this.edited = false,
    this.deleted = false,
    this.parentId,
    this.seq = 0,
    this.replyCount = 0,
    this.lastReplyAt,
    this.replyAuthorIds = const [],
    this.replyAuthorNames = const [],
    this.pending = false,
  });

  factory ChannelMessage.fromJson(Map<String, dynamic> json) {
    final thread = json['thread'] as Map<String, dynamic>?;
    final repliers = (thread?['recent_repliers'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
    return ChannelMessage(
      id: json['id'] as String,
      authorId: json['author_id'] as String,
      authorName: json['author_name'] as String,
      text: json['text'] as String?,
      sentAt: DateTime.parse(json['sent_at'] as String),
      edited: json['edited'] as bool? ?? false,
      deleted: json['deleted'] as bool? ?? false,
      parentId: json['parent_id'] as String?,
      seq: json['seq'] as int? ?? 0,
      replyCount: thread?['reply_count'] as int? ?? 0,
      lastReplyAt: thread?['last_reply_at'] == null
          ? null
          : DateTime.parse(thread!['last_reply_at'] as String),
      replyAuthorIds: [for (final r in repliers) r['id'] as String],
      replyAuthorNames: [for (final r in repliers) r['name'] as String],
    );
  }

  /// This message with a new thread summary, from a `thread:updated` event.
  ChannelMessage withThread(ThreadChanged thread) => ChannelMessage(
    id: id,
    authorId: authorId,
    authorName: authorName,
    text: text,
    sentAt: sentAt,
    edited: edited,
    deleted: deleted,
    parentId: parentId,
    seq: seq,
    replyCount: thread.replyCount,
    lastReplyAt: thread.lastReplyAt,
    replyAuthorIds: thread.replyAuthorIds,
    replyAuthorNames: thread.replyAuthorNames,
    pending: pending,
  );

  String get authorInitial => initialOf(authorName);

  Color get authorColor => avatarColorFor(authorId);

  /// Whether this message can sit under [previous]'s name and time: same
  /// author, same day and same clock minute. A message still sending keeps
  /// its own header so "Sending…" stays visible.
  bool continuesFrom(ChannelMessage? previous) =>
      previous != null &&
      !pending &&
      !previous.pending &&
      previous.authorId == authorId &&
      isSameMinute(previous.sentAt, sentAt);

  @override
  List<Object?> get props => [
    id,
    authorId,
    authorName,
    text,
    sentAt,
    edited,
    deleted,
    parentId,
    seq,
    replyCount,
    lastReplyAt,
    replyAuthorIds,
    replyAuthorNames,
    pending,
  ];
}

/// One page of channel history, oldest message first.
class MessagePage {
  final List<ChannelMessage> messages;

  /// Whether there are older messages before this page.
  final bool hasMore;

  /// When the user last read the channel; later messages are new to them.
  final DateTime? lastReadAt;

  const MessagePage({
    required this.messages,
    required this.hasMore,
    this.lastReadAt,
  });
}

/// A live change to a conversation's messages.
sealed class MessageChange {
  const MessageChange();
}

/// Someone (maybe this user, on any device) posted [message].
class MessageAdded extends MessageChange {
  final ChannelMessage message;

  const MessageAdded(this.message);
}

/// [message] was edited or deleted; replace the copy with the same id.
class MessageEdited extends MessageChange {
  final ChannelMessage message;

  const MessageEdited(this.message);
}

/// A reply was added to or removed from [messageId]'s thread.
class ThreadChanged extends MessageChange {
  final String messageId;
  final int replyCount;
  final DateTime? lastReplyAt;
  final List<String> replyAuthorIds;
  final List<String> replyAuthorNames;

  const ThreadChanged({
    required this.messageId,
    required this.replyCount,
    this.lastReplyAt,
    this.replyAuthorIds = const [],
    this.replyAuthorNames = const [],
  });
}
