import 'package:palvo/core/errors/spaces_exception.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'dart:math';

import 'package:palvo/core/utils/slug.dart';
import 'package:palvo/features/channel/models/channel_message.dart';
import 'package:palvo/features/home/models/channel.dart';
import 'package:palvo/features/home/models/direct_message.dart';
import 'package:palvo/features/members/models/invite_code.dart';
import 'package:palvo/features/members/models/join_request.dart';
import 'package:palvo/features/members/models/space_member.dart';
import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/features/profile/models/space_invite.dart';
import 'package:palvo/features/threads/models/thread.dart';
import 'package:palvo/mock/fixtures/conversation_messages.dart';
import 'package:palvo/mock/fixtures/channels.dart';
import 'package:palvo/mock/fixtures/direct_messages.dart';
import 'package:palvo/mock/fixtures/invites.dart';
import 'package:palvo/mock/fixtures/members.dart';
import 'package:palvo/mock/mock_config.dart';
import 'package:palvo/features/profile/models/member_verified.dart';

/// In-memory [SpacesRepository] that serves the active [MockScenario].
class MockSpacesRepository implements SpacesRepository {
  final MockScenario scenario;
  final Duration delay;

  MockSpacesRepository({MockScenario? scenario, this.delay = MockConfig.delay})
    : scenario = scenario ?? MockConfig.scenario;

  /// Spaces created this session, so they survive a reload.
  final List<Space> _created = [];

  @override
  Future<List<Space>> getMySpaces() async {
    await Future.delayed(delay);

    final error = scenario.spacesError;
    if (error != null) throw SpacesException(error);
    return [...scenario.spaces(), ..._created];
  }

  @override
  Future<Space> createSpace({
    required String name,
    required String type,
    String? allowedEmailDomain,
  }) async {
    await Future.delayed(delay);

    final error = scenario.createSpaceError;
    if (error != null) throw SpacesException(error);

    final now = DateTime.now().toUtc();
    final space = Space(
      id: 'mock-${now.microsecondsSinceEpoch}',
      name: name,
      slug: slugify(name),
      type: type,
      allowedEmailDomain: allowedEmailDomain,
      plan: 'free',
      createdBy: 'me',
      createdAt: now,
      updatedAt: now,
      role: SpaceRole.owner,
      status: SpaceStatus.verified,
    );
    _created.add(space);
    return space;
  }

  @override
  Future<SpaceInvite> lookupInvite(String code) async {
    await Future.delayed(delay);

    final error = scenario.inviteError;
    if (error != null) throw SpacesException(error);
    final invite = mockInvite(code);
    if (invite == null) {
      throw const SpacesException("This invite code isn't valid");
    }
    return invite;
  }

  @override
  Future<Space> requestToJoin({required String code, String? note}) async {
    final space = (await lookupInvite(code)).space;
    if (_created.any((s) => s.id == space.id)) {
      throw const SpacesException("You've already asked to join this space");
    }
    _created.add(space);
    return space;
  }

  // Per-space member state, seeded on first access so changes stick for the
  // session.
  final Map<String, List<SpaceMember>> _members = {};
  final Map<String, List<JoinRequest>> _requests = {};

  Future<void> _membersCall() async {
    await Future.delayed(delay);
    final error = scenario.membersError;
    if (error != null) throw SpacesException(error);
  }

  Future<String> _myRole(String spaceId) async {
    final spaces = [...scenario.spaces(), ..._created];
    final space = spaces.where((s) => s.id == spaceId).firstOrNull;
    return space?.role.name ?? SpaceRole.member.name;
  }

  Future<List<SpaceMember>> _membersOf(String spaceId) async =>
      _members[spaceId] ??= mockMembers(await _myRole(spaceId));

  Future<List<JoinRequest>> _requestsOf(String spaceId) async {
    final role = await _myRole(spaceId);
    // Only owners and admins see requests.
    final canVerify =
        role == SpaceRole.owner.name || role == SpaceRole.admin.name;
    return _requests[spaceId] ??= canVerify ? mockJoinRequests() : [];
  }

  @override
  Future<List<SpaceMember>> getMembers(String spaceId) async {
    await _membersCall();
    return List.of(await _membersOf(spaceId));
  }

  @override
  Future<List<JoinRequest>> getJoinRequests(String spaceId) async {
    await _membersCall();
    return List.of(await _requestsOf(spaceId));
  }

  @override
  Future<SpaceMember> verifyRequest(String spaceId, String requestId) async {
    await _membersCall();
    final requests = await _requestsOf(spaceId);
    final request = requests.firstWhere((r) => r.id == requestId);
    requests.remove(request);
    final member = SpaceMember(
      userId: request.userId,
      name: request.name,
      role: SpaceRole.member,
    );
    (await _membersOf(spaceId)).add(member);
    return member;
  }

  @override
  Future<void> declineRequest(String spaceId, String requestId) async {
    await _membersCall();
    (await _requestsOf(spaceId)).removeWhere((r) => r.id == requestId);
  }

  @override
  Future<SpaceMember> setMemberRole(
    String spaceId,
    String userId,
    SpaceRole role,
  ) async {
    await _membersCall();
    final members = await _membersOf(spaceId);
    final index = members.indexWhere((m) => m.userId == userId);
    return members[index] = members[index].copyWith(role: role);
  }

  @override
  Future<void> removeMember(String spaceId, String userId) async {
    await _membersCall();
    (await _membersOf(spaceId)).removeWhere((m) => m.userId == userId);
  }

  final Map<String, List<InviteCode>> _invites = {};
  final _random = Random();

  List<InviteCode> _invitesOf(String spaceId) =>
      _invites[spaceId] ??= mockInviteCodes();

  @override
  Future<List<InviteCode>> getInvites(String spaceId) async {
    await _membersCall();
    return List.of(_invitesOf(spaceId));
  }

  @override
  Future<InviteCode> createInvite(
    String spaceId, {
    required String label,
    required Duration expiresIn,
  }) async {
    await _membersCall();
    // No 0/O or 1/I, so codes are easy to read out.
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final code = String.fromCharCodes(
      List.generate(
        12,
        (_) => alphabet.codeUnitAt(_random.nextInt(alphabet.length)),
      ),
    );
    final now = DateTime.now().toUtc();
    final invite = InviteCode(
      id: 'mock-invite-${now.microsecondsSinceEpoch}',
      label: label,
      code: code,
      lastFour: code.substring(8),
      createdAt: now,
      expiresAt: now.add(expiresIn),
      status: InviteStatus.active,
    );
    // The list never keeps the full code.
    _invitesOf(spaceId).insert(
      0,
      InviteCode(
        id: invite.id,
        label: label,
        lastFour: invite.lastFour,
        createdAt: now,
        expiresAt: invite.expiresAt,
        status: InviteStatus.active,
      ),
    );
    return invite;
  }

  @override
  Future<InviteCode> revokeInvite(String spaceId, String inviteId) async {
    await _membersCall();
    final invites = _invitesOf(spaceId);
    final index = invites.indexWhere((i) => i.id == inviteId);
    return invites[index] = invites[index].copyWith(
      status: InviteStatus.revoked,
    );
  }

  final Map<String, List<Channel>> _channels = {};

  List<Channel> _channelsOf(String spaceId) =>
      _channels[spaceId] ??= mockChannels();

  @override
  Future<List<Channel>> getChannels(String spaceId) async {
    await Future.delayed(delay);
    // Private channels only show up for their members.
    return _channelsOf(
      spaceId,
    ).where((c) => c.isVisibleTo(mockCurrentUserId)).toList();
  }

  @override
  Future<Channel> createChannel(
    String spaceId, {
    required String name,
    required bool isPrivate,
    required bool adminsOnlyPost,
    List<String> memberIds = const [],
  }) async {
    await Future.delayed(delay);

    final error = scenario.createChannelError;
    if (error != null) throw SpacesException(error);
    final channels = _channelsOf(spaceId);
    if (channels.any((c) => c.name == name)) {
      throw SpacesException('#$name already exists');
    }

    final channel = Channel(
      id: 'mock-channel-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      isPrivate: isPrivate,
      adminsOnlyPost: adminsOnlyPost,
      // Like the server would: the creator is always a member.
      memberIds: isPrivate ? {mockCurrentUserId, ...memberIds}.toList() : [],
    );
    channels.add(channel);
    return channel;
  }

  // Seeded once so new conversations and read state stick for the session.
  List<DirectMessage>? _dms;

  List<DirectMessage> get _directMessages => _dms ??= mockDirectMessages();

  @override
  Future<List<DirectMessage>> getDirectMessages() async {
    await Future.delayed(delay);

    final error = scenario.directMessagesError;
    if (error != null) throw SpacesException(error);
    // Only conversations in spaces the user can open.
    final spaceIds = {
      for (final s in [...scenario.spaces(), ..._created])
        if (s.status == SpaceStatus.verified) s.id,
    };
    return _directMessages
        .where((dm) => spaceIds.contains(dm.spaceId))
        .toList();
  }

  @override
  Future<DirectMessage> openDirectMessage(String spaceId, String userId) async {
    await Future.delayed(delay);

    final error = scenario.directMessagesError;
    if (error != null) throw SpacesException(error);

    final existing = _directMessages
        .where((dm) => dm.spaceId == spaceId && dm.userId == userId)
        .firstOrNull;
    if (existing != null) return existing;

    final member = (await _membersOf(
      spaceId,
    )).firstWhere((m) => m.userId == userId);
    final dm = DirectMessage(
      id: 'mock-dm-${DateTime.now().microsecondsSinceEpoch}',
      spaceId: spaceId,
      userId: userId,
      name: member.name,
    );
    _directMessages.add(dm);
    return dm;
  }

  int _dmIndex(String conversationId) =>
      _directMessages.indexWhere((dm) => dm.id == conversationId);

  // Per-conversation history (oldest first) and last-read time, seeded on
  // first access. Channels and DMs share these, keyed by id.
  final Map<String, List<ChannelMessage>> _messages = {};
  final Map<String, DateTime?> _lastRead = {};

  List<ChannelMessage> _messagesOf(String conversationId) {
    return _messages.putIfAbsent(conversationId, () {
      final (messages, lastRead) = mockConversationMessages(conversationId);
      _lastRead[conversationId] = lastRead;
      return List.of(messages);
    });
  }

  @override
  Future<MessagePage> getMessages(
    String spaceId,
    String conversationId, {
    String? before,
    int limit = 30,
  }) async {
    // Older pages are slower, so the loading row is visible.
    await Future.delayed(before == null ? delay : delay * 3);

    final error = scenario.messagesError;
    if (error != null) throw SpacesException(error);

    final messages = _messagesOf(conversationId);
    final end = before == null
        ? messages.length
        : messages.indexWhere((m) => m.id == before);
    final start = (end - limit).clamp(0, end);
    return MessagePage(
      messages: messages.sublist(start, end),
      hasMore: start > 0,
      lastReadAt: _lastRead[conversationId],
    );
  }

  final Map<String, MessagePage> _cachedMessages = {};

  @override
  MessagePage? cachedMessages(String conversationId) =>
      _cachedMessages[conversationId];

  @override
  void cacheMessages(String conversationId, MessagePage page) =>
      _cachedMessages[conversationId] = page;

  @override
  Future<ChannelMessage> sendMessage(
    String spaceId,
    String conversationId,
    String text,
  ) async {
    await Future.delayed(delay);

    final error = scenario.sendMessageError;
    if (error != null) throw SpacesException(error);

    final members = await _membersOf(spaceId);
    final me = members.firstWhere((m) => m.userId == mockCurrentUserId);
    final now = DateTime.now().toUtc();
    final message = ChannelMessage(
      id: 'mock-msg-${now.microsecondsSinceEpoch}',
      authorId: me.userId,
      authorName: me.name,
      text: text,
      sentAt: now,
    );
    _messagesOf(conversationId).add(message);
    // Posting means you've read everything before it.
    _lastRead[conversationId] = now;
    final dm = _dmIndex(conversationId);
    if (dm != -1) {
      _directMessages[dm] = _directMessages[dm].copyWith(
        lastMessage: text,
        lastMessageAt: now,
        lastMessageFromMe: true,
        lastMessageDeleted: false,
        unreadCount: 0,
      );
    }
    return message;
  }

  @override
  Future<void> markRead(String spaceId, String conversationId) async {
    await Future.delayed(delay);
    _lastRead[conversationId] = DateTime.now().toUtc();
    final channels = _channelsOf(spaceId);
    final index = channels.indexWhere((c) => c.id == conversationId);
    if (index != -1) channels[index] = channels[index].copyWith(unreadCount: 0);
    final dm = _dmIndex(conversationId);
    if (dm != -1) {
      _directMessages[dm] = _directMessages[dm].copyWith(unreadCount: 0);
    }
  }

  // Thread replies by parent id (oldest first), and the threads the user
  // follows, by parent id. Seeded on first access.
  final Map<String, List<ChannelMessage>> _replies = {};
  Map<String, _Follow>? _followed;
  int _nextSeq = 1000;

  List<ChannelMessage> _repliesOf(String parentId) => _replies.putIfAbsent(
    parentId,
    () => List.of(mockThreadReplies(parentId).$1),
  );

  Map<String, _Follow> get _follows {
    if (_followed != null) return _followed!;
    // The fixture thread is followed in the first space the user can open.
    final space = scenario
        .spaces()
        .where((s) => s.status == SpaceStatus.verified)
        .firstOrNull;
    final readSeq = mockThreadReplies('c3-1').$2;
    return _followed = {
      if (space != null && readSeq != null)
        'c3-1': _Follow(space.id, 'c3', readSeq),
    };
  }

  ChannelMessage _parentOf(String conversationId, String parentId) {
    final parent = _messagesOf(
      conversationId,
    ).where((m) => m.id == parentId).firstOrNull;
    if (parent == null) throw const SpacesException('Message not found');
    return parent;
  }

  ThreadFollowState _stateOf(String parentId) {
    final follow = _follows[parentId];
    if (follow == null) return const ThreadFollowState(following: false);
    final unread = _repliesOf(parentId).where(
      (r) =>
          r.seq > follow.readSeq &&
          !r.deleted &&
          r.authorId != mockCurrentUserId,
    );
    return ThreadFollowState(following: true, unreadReplies: unread.length);
  }

  @override
  Future<ThreadPage> getThread(
    String spaceId,
    String conversationId,
    String parentId,
  ) async {
    await Future.delayed(delay);

    final error = scenario.messagesError;
    if (error != null) throw SpacesException(error);
    return ThreadPage(
      parent: _parentOf(conversationId, parentId),
      replies: List.of(_repliesOf(parentId)),
    );
  }

  @override
  Future<ChannelMessage> sendReply(
    String spaceId,
    String conversationId,
    String parentId,
    String text,
  ) async {
    await Future.delayed(delay);

    final error = scenario.sendMessageError;
    if (error != null) throw SpacesException(error);

    final members = await _membersOf(spaceId);
    final me = members.firstWhere((m) => m.userId == mockCurrentUserId);
    final now = DateTime.now().toUtc();
    final reply = ChannelMessage(
      id: 'mock-reply-${now.microsecondsSinceEpoch}',
      parentId: parentId,
      seq: _nextSeq++,
      authorId: me.userId,
      authorName: me.name,
      text: text,
      sentAt: now,
    );
    final replies = _repliesOf(parentId)..add(reply);

    // Update the parent's summary, like the server does.
    final messages = _messagesOf(conversationId);
    final index = messages.indexWhere((m) => m.id == parentId);
    if (index != -1) {
      final repliers = <String, String>{};
      for (final r in replies.reversed.where((r) => !r.deleted)) {
        repliers.putIfAbsent(r.authorId, () => r.authorName);
      }
      final top = repliers.entries.take(3);
      messages[index] = messages[index].withThread(
        ThreadChanged(
          messageId: parentId,
          replyCount: replies.where((r) => !r.deleted).length,
          lastReplyAt: now,
          replyAuthorIds: [for (final e in top) e.key],
          replyAuthorNames: [for (final e in top) e.value],
        ),
      );
    }
    // Replying follows the thread and reads it.
    _follows[parentId] = _Follow(spaceId, conversationId, reply.seq);
    return reply;
  }

  @override
  Future<ThreadFollowState> followThread(
    String spaceId,
    String conversationId,
    String parentId,
  ) async {
    await Future.delayed(delay);
    _parentOf(conversationId, parentId); // Not found, like the API.
    final latest = _repliesOf(parentId).fold(0, (a, r) => max(a, r.seq));
    _follows[parentId] = _Follow(spaceId, conversationId, latest);
    return _stateOf(parentId);
  }

  @override
  Future<void> unfollowThread(
    String spaceId,
    String conversationId,
    String parentId,
  ) async {
    await Future.delayed(delay);
    _follows.remove(parentId);
  }

  @override
  Future<ThreadFollowState> markThreadRead(
    String spaceId,
    String parentId,
    int seq,
  ) async {
    await Future.delayed(delay);
    final follow = _follows[parentId];
    if (follow != null && seq > follow.readSeq) {
      _follows[parentId] = _Follow(follow.spaceId, follow.conversationId, seq);
    }
    return _stateOf(parentId);
  }

  @override
  Future<List<ThreadSummary>> getThreads() async {
    await Future.delayed(delay);

    final spaceIds = {
      for (final s in [...scenario.spaces(), ..._created])
        if (s.status == SpaceStatus.verified) s.id,
    };
    final threads = <ThreadSummary>[];
    for (final MapEntry(key: parentId, value: follow) in _follows.entries) {
      final replies = _repliesOf(parentId);
      if (!spaceIds.contains(follow.spaceId) || replies.isEmpty) continue;
      final channel = _channelsOf(
        follow.spaceId,
      ).where((c) => c.id == follow.conversationId).firstOrNull;
      final dm = _dmIndex(follow.conversationId);
      final visible = replies.where((r) => !r.deleted).toList();
      threads.add(
        ThreadSummary(
          spaceId: follow.spaceId,
          channelId: follow.conversationId,
          channelName:
              channel?.name ?? (dm == -1 ? '' : _directMessages[dm].name),
          isDirect: dm != -1,
          parent: _parentOf(follow.conversationId, parentId),
          latestReplies: visible.sublist(
            (visible.length - 2).clamp(0, visible.length),
          ),
          unreadReplies: _stateOf(parentId).unreadReplies,
        ),
      );
    }
    return threads..sort(ThreadSummary.byRecent);
  }

  @override
  Stream<List<String>> typingIn(String spaceId, String conversationId) {
    // Someone is always mid-sentence in night-shift.
    return Stream.value(conversationId == 'c3' ? const ['Meena'] : const []);
  }

  // No live updates in mock mode.

  @override
  Stream<MessageChange> messageChangesIn(
    String spaceId,
    String conversationId,
  ) => const Stream.empty();

  @override
  Stream<MessageChange> threadChangesIn(
    String spaceId,
    String conversationId,
    String parentId,
  ) => const Stream.empty();

  @override
  Stream<void> get threadActivity => const Stream.empty();

  @override
  Stream<String> get conversationActivity => const Stream.empty();

  @override
  Stream<MemberVerified> get memberVerified => const Stream.empty();

  @override
  Stream<void> get liveUpdatesResumed => const Stream.empty();

  @override
  void sendTyping(String spaceId, String conversationId) {}
}

/// A followed thread: where it is, and the reply `seq` read up to.
class _Follow {
  final String spaceId;
  final String conversationId;
  final int readSeq;

  const _Follow(this.spaceId, this.conversationId, this.readSeq);
}
