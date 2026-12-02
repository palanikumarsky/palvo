import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/theme/avatar_colors.dart';

/// A one-to-one conversation inside a space, with its latest message preview.
class DirectMessage extends Equatable {
  final String id;
  final String spaceId;

  /// The other person in the conversation.
  final String userId;
  final String name;

  /// Null when nothing has been sent yet.
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final bool lastMessageFromMe;
  final bool lastMessageDeleted;
  final int unreadCount;

  const DirectMessage({
    required this.id,
    required this.spaceId,
    required this.userId,
    required this.name,
    this.lastMessage,
    this.lastMessageAt,
    this.lastMessageFromMe = false,
    this.lastMessageDeleted = false,
    this.unreadCount = 0,
  });

  factory DirectMessage.fromJson(Map<String, dynamic> json) {
    final last = json['last_message'] as Map<String, dynamic>?;
    return DirectMessage(
      id: json['id'] as String,
      spaceId: json['space_id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      lastMessage: last?['text'] as String?,
      lastMessageAt: last == null
          ? null
          : DateTime.parse(last['sent_at'] as String),
      lastMessageFromMe: last?['from_me'] as bool? ?? false,
      lastMessageDeleted: last?['deleted'] as bool? ?? false,
      unreadCount: json['unread_count'] as int? ?? 0,
    );
  }

  bool get hasMessages => lastMessageAt != null;

  /// Newest first; conversations without messages go last.
  static int byRecent(DirectMessage a, DirectMessage b) {
    final at = a.lastMessageAt, bt = b.lastMessageAt;
    if (at == null || bt == null) return at == null ? (bt == null ? 0 : 1) : -1;
    return bt.compareTo(at);
  }

  DirectMessage copyWith({
    String? lastMessage,
    DateTime? lastMessageAt,
    bool? lastMessageFromMe,
    bool? lastMessageDeleted,
    int? unreadCount,
  }) => DirectMessage(
    id: id,
    spaceId: spaceId,
    userId: userId,
    name: name,
    lastMessage: lastMessage ?? this.lastMessage,
    lastMessageAt: lastMessageAt ?? this.lastMessageAt,
    lastMessageFromMe: lastMessageFromMe ?? this.lastMessageFromMe,
    lastMessageDeleted: lastMessageDeleted ?? this.lastMessageDeleted,
    unreadCount: unreadCount ?? this.unreadCount,
  );

  String get initial => initialOf(name);

  // Same id → same color as on the members screen.
  Color get color => avatarColorFor(userId);

  @override
  List<Object?> get props => [
    id,
    spaceId,
    userId,
    name,
    lastMessage,
    lastMessageAt,
    lastMessageFromMe,
    lastMessageDeleted,
    unreadCount,
  ];
}
