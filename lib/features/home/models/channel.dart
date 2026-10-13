import 'package:equatable/equatable.dart';

/// A channel inside a space, as shown in the home screen list.
class Channel extends Equatable {
  final String id;

  /// Slug form, e.g. "front-desk"; shown with a leading #.
  final String name;

  /// Only members added to the channel can see it.
  final bool isPrivate;

  /// Members can read; only owners and admins post.
  final bool adminsOnlyPost;

  /// Who can see a private channel, creator included. Empty for public
  /// channels, which every verified member of the space can see.
  final List<String> memberIds;
  final int unreadCount;

  const Channel({
    required this.id,
    required this.name,
    this.isPrivate = false,
    this.adminsOnlyPost = false,
    this.memberIds = const [],
    this.unreadCount = 0,
  });

  factory Channel.fromJson(Map<String, dynamic> json) {
    return Channel(
      id: json['id'] as String,
      name: json['name'] as String,
      isPrivate: json['is_private'] as bool? ?? false,
      adminsOnlyPost: json['admins_only_post'] as bool? ?? false,
      memberIds: [
        for (final id in json['member_ids'] as List<dynamic>? ?? const [])
          id as String,
      ],
      unreadCount: json['unread_count'] as int? ?? 0,
    );
  }

  Channel copyWith({int? unreadCount}) => Channel(
    id: id,
    name: name,
    isPrivate: isPrivate,
    adminsOnlyPost: adminsOnlyPost,
    memberIds: memberIds,
    unreadCount: unreadCount ?? this.unreadCount,
  );

  /// Whether [userId] can see and open this channel.
  bool isVisibleTo(String? userId) =>
      !isPrivate || (userId != null && memberIds.contains(userId));

  @override
  List<Object?> get props => [
    id,
    name,
    isPrivate,
    adminsOnlyPost,
    memberIds,
    unreadCount,
  ];
}
