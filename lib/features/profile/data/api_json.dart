import 'package:palvo/features/channel/models/channel_message.dart';
import 'package:palvo/features/home/models/channel.dart';
import 'package:palvo/features/home/models/direct_message.dart';
import 'package:palvo/features/members/models/invite_code.dart';
import 'package:palvo/features/members/models/join_request.dart';
import 'package:palvo/features/members/models/space_member.dart';
import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/features/threads/models/thread.dart';

/// Builds the app's models from palvo-api responses (`/api/v1`).
///
/// The models' own `fromJson` constructors read the mock fixtures' shape,
/// which differs from the API's, so the API's shape is handled here.
typedef Json = Map<String, dynamic>;

const String deletedUserName = 'Deleted user';

DateTime _date(Object? value) => DateTime.parse(value as String);

DateTime? _dateOrNull(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

/// `SpaceOut` from `POST /spaces`, which has no role or status: the creator
/// is its verified owner.
Space spaceFromCreated(Json json) =>
    Space.fromJson({...json, 'role': 'owner', 'status': 'verified'});

/// `MemberOut` of a verified member.
SpaceMember memberFromApi(Json json) {
  final user = json['user'] as Json;
  return SpaceMember(
    userId: user['id'] as String,
    name: user['name'] as String,
    role: SpaceRole.fromJson(json['role'] as String?),
  );
}

/// `MemberOut` of a pending member. The request id is the membership id.
JoinRequest joinRequestFromApi(Json json) {
  final user = json['user'] as Json;
  return JoinRequest(
    id: json['id'] as String,
    userId: user['id'] as String,
    name: user['name'] as String,
    email: user['email'] as String,
    requestedAt: _date(json['requested_at']),
    inviteLabel: json['invite_label'] as String?,
    note: json['join_note'] as String?,
  );
}

/// `InviteOut` from the invites list or a revoke.
InviteCode inviteFromApi(Json json) {
  final status = json['status'] as String?;
  return InviteCode(
    id: json['id'] as String,
    label: json['label'] as String? ?? '',
    lastFour: json['code_hint'] as String,
    createdAt: _date(json['created_at']),
    expiresAt: _date(json['expires_at']),
    // The API says "unused" for a code that can still be used.
    status: status == 'unused'
        ? InviteStatus.active
        : InviteStatus.fromJson(status),
    usedByName: (json['used_by'] as Json?)?['name'] as String?,
    usedAt: _dateOrNull(json['used_at']),
  );
}

/// `InviteCreated`: the only response that carries the full code.
InviteCode inviteFromCreated(Json json) {
  final code = json['code'] as String;
  return InviteCode(
    id: json['id'] as String,
    label: json['label'] as String? ?? '',
    code: code,
    lastFour: code.substring(code.length - 4),
    createdAt: DateTime.now(),
    expiresAt: _date(json['expires_at']),
    status: InviteStatus.active,
  );
}

/// `ChannelOut` of a (non-direct) channel. The API only returns channels the
/// caller can see, so a private one gets [myId] as its member, which keeps
/// [Channel.isVisibleTo] true for them.
Channel channelFromApi(Json json, String? myId) {
  final isPrivate = json['is_private'] as bool? ?? false;
  return Channel(
    id: json['id'] as String,
    name: json['name'] as String,
    isPrivate: isPrivate,
    adminsOnlyPost: json['admin_only_posting'] as bool? ?? false,
    memberIds: isPrivate && myId != null ? [myId] : const [],
    unreadCount: json['unread_count'] as int? ?? 0,
  );
}

/// `ChannelOut` of a direct channel, seen from [myId]'s side.
DirectMessage directMessageFromApi(Json json, String? myId) {
  final peer = json['dm_peer'] as Json?;
  final last = json['last_message'] as Json?;
  final preview = last?['body_preview'] as String?;
  return DirectMessage(
    id: json['id'] as String,
    spaceId: json['space_id'] as String,
    userId: peer?['id'] as String? ?? '',
    name: peer?['name'] as String? ?? deletedUserName,
    lastMessage: preview,
    lastMessageAt: _dateOrNull(last?['created_at']),
    lastMessageFromMe:
        myId != null && (last?['sender'] as Json?)?['id'] == myId,
    lastMessageDeleted: last != null && preview == null,
    unreadCount: json['unread_count'] as int? ?? 0,
  );
}

/// `MessageOut`.
ChannelMessage messageFromApi(Json json) {
  final sender = json['sender'] as Json?;
  final repliers = (json['reply_participants'] as List<dynamic>? ?? const [])
      .cast<Json>();
  return ChannelMessage(
    id: json['id'] as String,
    authorId: sender?['id'] as String? ?? '',
    authorName: sender?['name'] as String? ?? deletedUserName,
    text: json['body'] as String?,
    sentAt: _date(json['created_at']),
    edited: json['edited_at'] != null,
    deleted: json['deleted_at'] != null,
    parentId: json['parent_id'] as String?,
    seq: json['seq'] as int? ?? 0,
    replyCount: json['reply_count'] as int? ?? 0,
    lastReplyAt: _dateOrNull(json['last_reply_at']),
    replyAuthorIds: [for (final r in repliers) r['id'] as String],
    replyAuthorNames: [for (final r in repliers) r['name'] as String],
  );
}

/// A `thread:updated` event.
ThreadChanged threadChangedFromApi(Json json) {
  final repliers = (json['reply_participants'] as List<dynamic>? ?? const [])
      .cast<Json>();
  return ThreadChanged(
    messageId: json['message_id'] as String,
    replyCount: json['reply_count'] as int? ?? 0,
    lastReplyAt: _dateOrNull(json['last_reply_at']),
    replyAuthorIds: [for (final r in repliers) r['id'] as String],
    replyAuthorNames: [for (final r in repliers) r['name'] as String],
  );
}

/// `ThreadStateOut`, from following a thread or marking it read.
ThreadFollowState threadStateFromApi(Json json) => ThreadFollowState(
  following: json['following'] as bool? ?? false,
  unreadReplies: json['unread_replies'] as int? ?? 0,
);

/// `ThreadOut` from `GET /spaces/{space_id}/threads`.
ThreadSummary threadSummaryFromApi(Json json, String spaceId) {
  final channel = json['channel'] as Json;
  return ThreadSummary(
    spaceId: spaceId,
    channelId: channel['id'] as String,
    channelName: channel['name'] as String,
    isDirect: channel['is_direct'] as bool? ?? false,
    parent: messageFromApi(json['parent'] as Json),
    latestReplies: [
      for (final r in json['latest_replies'] as List<dynamic>)
        messageFromApi(r as Json),
    ],
    unreadReplies: json['unread_replies'] as int? ?? 0,
  );
}

/// The API's `expires_in` choices for an invite.
const Map<String, Duration> inviteExpiryOptions = {
  '10m': Duration(minutes: 10),
  '1h': Duration(hours: 1),
  '24h': Duration(hours: 24),
  '7d': Duration(days: 7),
};

/// The shortest API choice that lasts at least [expiresIn] (7d at most).
String inviteExpiryKey(Duration expiresIn) {
  for (final entry in inviteExpiryOptions.entries) {
    if (entry.value >= expiresIn) return entry.key;
  }
  return inviteExpiryOptions.keys.last;
}
