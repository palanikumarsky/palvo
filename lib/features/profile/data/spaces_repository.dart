import 'package:palvo/features/channel/models/channel_message.dart';
import 'package:palvo/features/home/models/channel.dart';
import 'package:palvo/features/home/models/direct_message.dart';
import 'package:palvo/features/members/models/invite_code.dart';
import 'package:palvo/features/members/models/join_request.dart';
import 'package:palvo/features/members/models/space_member.dart';
import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/features/profile/models/space_invite.dart';
import 'package:palvo/features/threads/models/thread.dart';
import 'package:palvo/features/profile/models/member_verified.dart';

/// Contract for the signed-in user's spaces. Screens depend only on this, so
/// the mock and real (dio) implementations can be swapped freely.
///
/// Implementations throw [SpacesException] for expected failures.
abstract class SpacesRepository {
  Future<List<Space>> getMySpaces();

  /// Creates a space owned by the current user. [type] is `organization` or
  /// `community`.
  Future<Space> createSpace({
    required String name,
    required String type,
    String? allowedEmailDomain,
  });

  /// Looks up an invite code (without dashes) before joining.
  Future<SpaceInvite> lookupInvite(String code);

  /// Asks to join with [code]. Returns the space with a pending status until
  /// an admin verifies the user.
  Future<Space> requestToJoin({required String code, String? note});

  /// Verified members of [spaceId].
  Future<List<SpaceMember>> getMembers(String spaceId);

  /// Requests waiting for an admin of [spaceId] to verify them.
  Future<List<JoinRequest>> getJoinRequests(String spaceId);

  /// Verifies a request, returning the new member.
  Future<SpaceMember> verifyRequest(String spaceId, String requestId);

  Future<void> declineRequest(String spaceId, String requestId);

  Future<SpaceMember> setMemberRole(
    String spaceId,
    String userId,
    SpaceRole role,
  );

  /// Removes a member: signs them out and takes them out of private channels
  /// and DMs. Their messages stay.
  Future<void> removeMember(String spaceId, String userId);

  /// Invite codes of [spaceId], newest first.
  Future<List<InviteCode>> getInvites(String spaceId);

  /// Creates a single-use code. The result carries the full [InviteCode.code].
  Future<InviteCode> createInvite(
    String spaceId, {
    required String label,
    required Duration expiresIn,
  });

  Future<InviteCode> revokeInvite(String spaceId, String inviteId);

  /// Channels of [spaceId] the current user can see.
  Future<List<Channel>> getChannels(String spaceId);

  /// Creates a channel; [name] is the slug. For a private channel,
  /// [memberIds] is everyone who can see it and must include the creator;
  /// public channels pass an empty list.
  Future<Channel> createChannel(
    String spaceId, {
    required String name,
    required bool isPrivate,
    required bool adminsOnlyPost,
    List<String> memberIds = const [],
  });

  /// The user's conversations across all their spaces.
  Future<List<DirectMessage>> getDirectMessages();

  /// The conversation with [userId] in [spaceId], started if there isn't
  /// one yet.
  Future<DirectMessage> openDirectMessage(String spaceId, String userId);

  // The calls below take a conversation id: a channel's or a DM's.

  /// A page of [conversationId]'s history. Without [before] it's the latest
  /// messages; pass the oldest loaded message id to page further back.
  Future<MessagePage> getMessages(
    String spaceId,
    String conversationId, {
    String? before,
    int limit = 30,
  });

  /// What [conversationId] showed when it was last closed, to show straight
  /// away while [getMessages] fetches the latest. Null if it hasn't been
  /// opened this session.
  MessagePage? cachedMessages(String conversationId);

  void cacheMessages(String conversationId, MessagePage page);

  Future<ChannelMessage> sendMessage(
    String spaceId,
    String conversationId,
    String text,
  );

  /// Marks everything in [conversationId] as read.
  Future<void> markRead(String spaceId, String conversationId);

  // Threads are one level deep, under a top-level message ([parentId]) in
  // a channel or DM ([conversationId]).

  /// [parentId] and all of its replies.
  Future<ThreadPage> getThread(
    String spaceId,
    String conversationId,
    String parentId,
  );

  /// Replies in [parentId]'s thread. Replying follows the thread.
  Future<ChannelMessage> sendReply(
    String spaceId,
    String conversationId,
    String parentId,
    String text,
  );

  /// Follows [parentId]'s thread; the replies already in it count as read.
  Future<ThreadFollowState> followThread(
    String spaceId,
    String conversationId,
    String parentId,
  );

  Future<void> unfollowThread(
    String spaceId,
    String conversationId,
    String parentId,
  );

  /// Marks [parentId]'s thread read up to reply [seq] (never backwards).
  /// Changes nothing for a thread the user doesn't follow, so it's also how
  /// to find out whether they do.
  Future<ThreadFollowState> markThreadRead(
    String spaceId,
    String parentId,
    int seq,
  );

  /// Threads the user follows that have replies, across all their spaces,
  /// most recent reply first.
  Future<List<ThreadSummary>> getThreads();

  /// Names of people currently typing in [conversationId].
  Stream<List<String>> typingIn(String spaceId, String conversationId);

  // Live updates. Without a realtime connection these never fire.

  /// New, edited and deleted messages in [conversationId], and changes to
  /// their threads, as they happen.
  Stream<MessageChange> messageChangesIn(String spaceId, String conversationId);

  /// Replies to [parentId] as they're posted, edited and deleted, edits to
  /// [parentId] itself, and changes to its reply count.
  Stream<MessageChange> threadChangesIn(
    String spaceId,
    String conversationId,
    String parentId,
  );

  /// Fires whenever a reply is posted, edited or deleted anywhere the user
  /// can see, so the followed threads may have changed.
  Stream<void> get threadActivity;

  /// The conversation id whenever something in it may have changed its
  /// preview or unread count.
  Stream<String> get conversationActivity;

  /// An admin verified one of the user's pending requests to join.
  Stream<MemberVerified> get memberVerified;

  /// Fires after live updates were interrupted (network, app in the
  /// background). Anything shown may be stale: reload it.
  Stream<void> get liveUpdatesResumed;

  /// Tells the others in [conversationId] that this user is typing. Call on
  /// every keystroke; it's throttled.
  void sendTyping(String spaceId, String conversationId);
}
