import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:palvo/core/theme/avatar_colors.dart';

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
      replyCount: thread?['reply_count'] as int? ?? 0,
      lastReplyAt: thread?['last_reply_at'] == null
          ? null
          : DateTime.parse(thread!['last_reply_at'] as String),
      replyAuthorIds: [for (final r in repliers) r['id'] as String],
      replyAuthorNames: [for (final r in repliers) r['name'] as String],
    );
  }

  String get authorInitial => initialOf(authorName);

  Color get authorColor => avatarColorFor(authorId);

  @override
  List<Object?> get props => [
    id,
    authorId,
    authorName,
    text,
    sentAt,
    edited,
    deleted,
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
