import 'dart:async';

import 'package:dio/dio.dart';
import 'package:palvo/core/errors/spaces_exception.dart';
import 'package:palvo/core/realtime/realtime_connection.dart';
import 'package:palvo/features/channel/models/channel_message.dart';
import 'package:palvo/features/home/models/channel.dart';
import 'package:palvo/features/home/models/direct_message.dart';
import 'package:palvo/features/members/models/invite_code.dart';
import 'package:palvo/features/members/models/join_request.dart';
import 'package:palvo/features/members/models/space_member.dart';
import 'package:palvo/features/profile/data/api_json.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/features/profile/models/space_invite.dart';
import 'package:palvo/features/threads/models/thread.dart';
import 'package:palvo/features/profile/models/member_verified.dart';

/// Real backend implementation, against `/api/v1`. The access token is
/// attached by the AuthInterceptor on [_dio]. Live updates come from
/// [_realtime], when given.
class DioSpacesRepository implements SpacesRepository {
  /// The most the API returns per page of replies or threads.
  static const replyPageSize = 100;
  static const threadsPageSize = 50;

  /// Someone shows as typing this long after their last `typing` event.
  static const typingTimeout = Duration(seconds: 5);

  /// The API relays at most one `typing` every 2 s per user and channel.
  static const typingThrottle = Duration(seconds: 2);

  final Dio _dio;
  final RealtimeConnection? _realtime;

  /// The signed-in user, to tell which DM messages are theirs.
  final String? _myId;

  DioSpacesRepository(
    this._dio, {
    required String? currentUserId,
    RealtimeConnection? realtime,
  }) : _myId = currentUserId,
       _realtime = realtime;

  /// Invites looked up by code, to describe the space after joining (the
  /// accept response only has ids).
  final Map<String, Space> _invitedSpaces = {};

  /// Membership ids by `spaceId/userId`. The API removes members by
  /// membership id; the app knows them by user id.
  final Map<String, String> _memberIds = {};

  /// Paging cursors by the oldest message id of the page they continue.
  final Map<String, String> _cursors = {};

  /// Newest loaded message id per conversation, for [markRead].
  final Map<String, String> _newestMessageIds = {};

  /// See [cachedMessages].
  final Map<String, MessagePage> _cachedMessages = {};

  // --- Requests ---------------------------------------------------------

  Future<T> _send<T>(Future<Response<T>> Function() request) async {
    try {
      return (await request()).data as T;
    } on DioException catch (e) {
      throw SpacesException.fromDio(e);
    }
  }

  Future<Json> _getObject(String path, {Map<String, dynamic>? query}) =>
      _send(() => _dio.get<Json>(path, queryParameters: query));

  Future<List<Json>> _getList(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    final list = await _send(
      () => _dio.get<List<dynamic>>(path, queryParameters: query),
    );
    return list.cast<Json>();
  }

  Future<Json> _post(String path, [Object? body]) =>
      _send(() => _dio.post<Json>(path, data: body));

  // --- Spaces -----------------------------------------------------------

  @override
  Future<List<Space>> getMySpaces() async {
    final spaces = await _getList('/me/spaces');
    return spaces.map(Space.fromJson).toList();
  }

  @override
  Future<Space> createSpace({
    required String name,
    required String type,
    String? allowedEmailDomain,
  }) async {
    final json = await _post('/spaces', {
      'name': name,
      'type': type,
      'allowed_email_domain': allowedEmailDomain,
    });
    return spaceFromCreated(json);
  }

  @override
  Future<SpaceInvite> lookupInvite(String code) async {
    final json = await _getObject('/invites/$code');
    final space = json['space'] as Json;
    final now = DateTime.now();
    // The preview only shows the space's name and type; the rest isn't
    // known until the user is verified.
    final preview = Space(
      id: 'invite:$code',
      name: space['name'] as String,
      slug: '',
      type: space['type'] as String,
      plan: '',
      createdBy: '',
      createdAt: now,
      updatedAt: now,
      role: SpaceRole.member,
      status: SpaceStatus.unknown,
    );
    _invitedSpaces[code] = preview;
    return SpaceInvite(
      code: code,
      space: preview,
      invitedBy: (json['invited_by'] as Json)['name'] as String,
      expiresAt: DateTime.parse(json['expires_at'] as String),
    );
  }

  @override
  Future<Space> requestToJoin({required String code, String? note}) async {
    final json = await _post('/invites/$code/accept', {'note': note});
    final preview = _invitedSpaces[code];
    final now = DateTime.now();
    return Space(
      id: json['space_id'] as String,
      name: preview?.name ?? '',
      slug: '',
      type: preview?.type ?? '',
      plan: '',
      createdBy: '',
      createdAt: now,
      updatedAt: now,
      role: SpaceRole.member,
      status: SpaceStatus.fromJson(json['status'] as String?),
    );
  }

  // --- Members (admin only in the API) ----------------------------------

  String _memberPath(String spaceId) => '/spaces/$spaceId/members';

  @override
  Future<List<SpaceMember>> getMembers(String spaceId) async {
    final members = await _getList(
      _memberPath(spaceId),
      query: {'status': 'verified'},
    );
    for (final m in members) {
      _memberIds['$spaceId/${(m['user'] as Json)['id']}'] = m['id'] as String;
    }
    return members.map(memberFromApi).toList();
  }

  @override
  Future<List<JoinRequest>> getJoinRequests(String spaceId) async {
    final pending = await _getList(
      _memberPath(spaceId),
      query: {'status': 'pending'},
    );
    return pending.map(joinRequestFromApi).toList();
  }

  @override
  Future<SpaceMember> verifyRequest(String spaceId, String requestId) async {
    final json = await _post('${_memberPath(spaceId)}/$requestId/verify');
    _memberIds['$spaceId/${(json['user'] as Json)['id']}'] = requestId;
    return memberFromApi(json);
  }

  @override
  Future<void> declineRequest(String spaceId, String requestId) =>
      _post('${_memberPath(spaceId)}/$requestId/decline');

  // TODO: the API has no endpoint to change a member's role yet.
  @override
  Future<SpaceMember> setMemberRole(
    String spaceId,
    String userId,
    SpaceRole role,
  ) => throw const SpacesException("Changing roles isn't available yet.");

  @override
  Future<void> removeMember(String spaceId, String userId) async {
    final key = '$spaceId/$userId';
    if (!_memberIds.containsKey(key)) await getMembers(spaceId);
    final memberId = _memberIds[key];
    if (memberId == null) {
      throw const SpacesException('This person is no longer a member.');
    }
    await _send(() => _dio.delete<void>('${_memberPath(spaceId)}/$memberId'));
    _memberIds.remove(key);
  }

  // --- Invites ----------------------------------------------------------

  @override
  Future<List<InviteCode>> getInvites(String spaceId) async {
    final invites = await _getList('/spaces/$spaceId/invites');
    return invites.map(inviteFromApi).toList();
  }

  @override
  Future<InviteCode> createInvite(
    String spaceId, {
    required String label,
    required Duration expiresIn,
  }) async {
    final json = await _post('/spaces/$spaceId/invites', {
      'label': label.trim().isEmpty ? null : label.trim(),
      'expires_in': inviteExpiryKey(expiresIn),
    });
    return inviteFromCreated(json);
  }

  @override
  Future<InviteCode> revokeInvite(String spaceId, String inviteId) async {
    final json = await _post('/spaces/$spaceId/invites/$inviteId/revoke');
    return inviteFromApi(json);
  }

  // --- Channels and DMs -------------------------------------------------

  @override
  Future<List<Channel>> getChannels(String spaceId) async {
    final channels = await _getList('/spaces/$spaceId/channels');
    return [
      // DMs come back here too; they have their own list.
      for (final c in channels)
        if (c['is_direct'] != true) channelFromApi(c, _myId),
    ];
  }

  @override
  Future<Channel> createChannel(
    String spaceId, {
    required String name,
    required bool isPrivate,
    required bool adminsOnlyPost,
    List<String> memberIds = const [],
  }) async {
    final json = await _post('/spaces/$spaceId/channels', {
      'name': name,
      'is_private': isPrivate,
      'admin_only_posting': adminsOnlyPost,
      if (isPrivate) 'member_ids': memberIds,
    });
    return channelFromApi(json, _myId);
  }

  @override
  Future<List<DirectMessage>> getDirectMessages() async {
    // The API lists DMs per space.
    final spaces = await getMySpaces();
    final perSpace = await Future.wait([
      for (final space in spaces) _getList('/spaces/${space.id}/dms'),
    ]);
    return [
      for (final dms in perSpace)
        for (final dm in dms) directMessageFromApi(dm, _myId),
    ]..sort(DirectMessage.byRecent);
  }

  @override
  Future<DirectMessage> openDirectMessage(String spaceId, String userId) async {
    final json = await _post('/spaces/$spaceId/dms', {'user_id': userId});
    return directMessageFromApi(json, _myId);
  }

  // --- Messages ---------------------------------------------------------

  String _channelPath(String spaceId, String conversationId) =>
      '/spaces/$spaceId/channels/$conversationId';

  @override
  Future<MessagePage> getMessages(
    String spaceId,
    String conversationId, {
    String? before,
    int limit = 30,
  }) async {
    final path = _channelPath(spaceId, conversationId);
    String? cursor;
    if (before != null) {
      cursor = _cursors[before];
      // No cursor means the last page said there was nothing older.
      if (cursor == null) {
        return const MessagePage(messages: [], hasMore: false);
      }
    }

    final firstPage = before == null;
    final results = await Future.wait([
      _getObject(
        '$path/messages',
        query: {'limit': limit, if (cursor != null) 'before': cursor},
      ),
      // The channel's read marker, for the "new messages" line.
      if (firstPage) _getObject(path),
    ]);
    final page = results.first;
    final channel = firstPage ? results.last : null;

    // The API sends newest first; the app wants oldest first.
    final messages = [
      for (final m in (page['items'] as List<dynamic>).reversed)
        messageFromApi(m as Json),
    ];
    final nextCursor = page['next_cursor'] as String?;
    if (messages.isNotEmpty) {
      if (nextCursor != null) _cursors[messages.first.id] = nextCursor;
      if (firstPage) _newestMessageIds[conversationId] = messages.last.id;
    }

    return MessagePage(
      messages: messages,
      hasMore: page['has_more'] as bool? ?? false,
      lastReadAt: channel == null
          ? null
          : _lastReadAt(channel['last_read_message_id'] as String?, messages),
    );
  }

  /// When the user last read, from the id of the last message they read.
  static DateTime? _lastReadAt(String? lastReadId, List<ChannelMessage> page) {
    // Never opened: no "new messages" line rather than one above everything.
    if (lastReadId == null || page.isEmpty) return null;
    for (final m in page) {
      if (m.id == lastReadId) return m.sentAt;
    }
    // Read up to something older than this page: all of it is new.
    return page.first.sentAt.subtract(const Duration(microseconds: 1));
  }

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
    final json = await _post(
      '${_channelPath(spaceId, conversationId)}/messages',
      {'body': text},
    );
    final message = messageFromApi(json);
    _newestMessageIds[conversationId] = message.id;
    return message;
  }

  @override
  Future<void> markRead(String spaceId, String conversationId) async {
    final path = _channelPath(spaceId, conversationId);
    var newest = _newestMessageIds[conversationId];
    if (newest == null) {
      final page = await _getObject('$path/messages', query: {'limit': 1});
      final items = page['items'] as List<dynamic>;
      if (items.isEmpty) return;
      newest = (items.first as Json)['id'] as String;
    }
    await _post('$path/read', {'message_id': newest});
  }

  // --- Threads ----------------------------------------------------------

  String _threadPath(String spaceId, String conversationId, String parentId) =>
      '${_channelPath(spaceId, conversationId)}/messages/$parentId';

  @override
  Future<ThreadPage> getThread(
    String spaceId,
    String conversationId,
    String parentId,
  ) async {
    final path = '${_threadPath(spaceId, conversationId, parentId)}/replies';
    final replies = <ChannelMessage>[];
    Json page;
    var afterSeq = 0;
    // Replies come by `seq`, a page at a time; threads are short, so load
    // them all.
    do {
      page = await _getObject(
        path,
        query: {'after_seq': afterSeq, 'limit': replyPageSize},
      );
      replies.addAll([
        for (final r in page['items'] as List<dynamic>)
          messageFromApi(r as Json),
      ]);
      afterSeq = page['next_after_seq'] as int? ?? afterSeq;
    } while (page['has_more'] == true);

    // Edits move a reply's `seq`, so show them by when they were sent.
    replies.sort((a, b) => a.sentAt.compareTo(b.sentAt));
    return ThreadPage(
      parent: messageFromApi(page['parent'] as Json),
      replies: replies,
    );
  }

  @override
  Future<ChannelMessage> sendReply(
    String spaceId,
    String conversationId,
    String parentId,
    String text,
  ) async {
    final json = await _post(
      '${_channelPath(spaceId, conversationId)}/messages',
      {'body': text, 'parent_id': parentId},
    );
    return messageFromApi(json);
  }

  @override
  Future<ThreadFollowState> followThread(
    String spaceId,
    String conversationId,
    String parentId,
  ) async {
    final json = await _post(
      '${_threadPath(spaceId, conversationId, parentId)}/follow',
    );
    return threadStateFromApi(json);
  }

  @override
  Future<void> unfollowThread(
    String spaceId,
    String conversationId,
    String parentId,
  ) => _send(
    () => _dio.delete<void>(
      '${_threadPath(spaceId, conversationId, parentId)}/follow',
    ),
  );

  @override
  Future<ThreadFollowState> markThreadRead(
    String spaceId,
    String parentId,
    int seq,
  ) async {
    final json = await _post('/spaces/$spaceId/threads/$parentId/read', {
      'last_read_reply_seq': seq,
    });
    return threadStateFromApi(json);
  }

  @override
  Future<List<ThreadSummary>> getThreads() async {
    // The API lists threads per space.
    // TODO: only the most recent page per space; page further on scroll.
    final spaces = await getMySpaces();
    final perSpace = await Future.wait([
      for (final space in spaces)
        _getObject(
          '/spaces/${space.id}/threads',
          query: {'limit': threadsPageSize},
        ),
    ]);
    return [
      for (final (i, page) in perSpace.indexed)
        for (final t in page['items'] as List<dynamic>)
          threadSummaryFromApi(t as Json, spaces[i].id),
    ]..sort(ThreadSummary.byRecent);
  }

  // --- Live updates -----------------------------------------------------

  /// When `typing` was last sent, per conversation.
  final Map<String, DateTime> _typingSentAt = {};

  Stream<RealtimeEvent> _eventsIn(String conversationId) =>
      (_realtime?.events ?? const Stream<RealtimeEvent>.empty()).where(
        (e) => e.data['channel_id'] == conversationId,
      );

  @override
  Stream<MessageChange> messageChangesIn(
    String spaceId,
    String conversationId,
  ) => _eventsIn(conversationId).expand((event) {
    final data = event.data;
    // Replies live in their thread; `thread:updated` covers the channel.
    final isReply = data['parent_id'] != null;
    switch (event.name) {
      case 'message:new' when !isReply:
        final message = messageFromApi(data);
        _newestMessageIds[conversationId] = message.id;
        return [MessageAdded(message)];
      case 'message:updated' || 'message:deleted' when !isReply:
        return [MessageEdited(messageFromApi(data))];
      case 'thread:updated':
        return [threadChangedFromApi(data)];
      default:
        return const <MessageChange>[];
    }
  });

  @override
  Stream<MessageChange> threadChangesIn(
    String spaceId,
    String conversationId,
    String parentId,
  ) => _eventsIn(conversationId).expand((event) {
    final data = event.data;
    final isReply = data['parent_id'] == parentId;
    switch (event.name) {
      case 'message:new' when isReply:
        return [MessageAdded(messageFromApi(data))];
      case 'message:updated' || 'message:deleted'
          when isReply || data['id'] == parentId:
        return [MessageEdited(messageFromApi(data))];
      case 'thread:updated' when data['message_id'] == parentId:
        return [threadChangedFromApi(data)];
      default:
        return const <MessageChange>[];
    }
  });

  @override
  Stream<void> get threadActivity =>
      (_realtime?.events ?? const Stream<RealtimeEvent>.empty())
          .where(
            (e) => switch (e.name) {
              'thread:updated' => true,
              'message:new' ||
              'message:updated' ||
              'message:deleted' => e.data['parent_id'] != null,
              _ => false,
            },
          )
          .map((_) {});

  @override
  Stream<String> get conversationActivity =>
      (_realtime?.events ?? const Stream<RealtimeEvent>.empty())
          .where(
            (e) => switch (e.name) {
              // Replies don't change previews or unread counts.
              'message:new' ||
              'message:updated' ||
              'message:deleted' => e.data['parent_id'] == null,
              // Read on another of this user's devices.
              'channel:read' => e.data['user_id'] == _myId,
              _ => false,
            },
          )
          .map((e) => e.data['channel_id'] as String);

  @override
  Stream<MemberVerified> get memberVerified =>
      (_realtime?.events ?? const Stream<RealtimeEvent>.empty())
          .where((e) => e.name == 'member_verified')
          .map((e) => MemberVerified.fromJson(e.data));

  @override
  Stream<void> get liveUpdatesResumed =>
      _realtime?.reconnected ?? const Stream.empty();

  @override
  Stream<List<String>> typingIn(String spaceId, String conversationId) {
    // name and expiry timer per user id.
    final typing = <String, (String, Timer)>{};
    StreamSubscription<RealtimeEvent>? events;
    late final StreamController<List<String>> controller;

    void publish() =>
        controller.add([for (final (name, _) in typing.values) name]);

    void stopped(String? userId) {
      final entry = typing.remove(userId);
      if (entry == null) return;
      entry.$2.cancel();
      publish();
    }

    void onEvent(RealtimeEvent event) {
      switch (event.name) {
        case 'typing':
          final user = event.data['user'] as Json;
          final id = user['id'] as String;
          if (id == _myId) return;
          typing[id]?.$2.cancel();
          typing[id] = (
            user['name'] as String,
            Timer(typingTimeout, () => stopped(id)),
          );
          publish();
        case 'message:new':
          // Their message arrived: they've stopped typing.
          stopped((event.data['sender'] as Json?)?['id'] as String?);
      }
    }

    controller = StreamController<List<String>>(
      onListen: () => events = _eventsIn(conversationId).listen(onEvent),
      onCancel: () {
        for (final (_, timer) in typing.values) {
          timer.cancel();
        }
        return events?.cancel();
      },
    );
    return controller.stream;
  }

  @override
  void sendTyping(String spaceId, String conversationId) {
    final realtime = _realtime;
    if (realtime == null) return;
    final now = DateTime.now();
    final last = _typingSentAt[conversationId];
    if (last != null && now.difference(last) < typingThrottle) return;
    _typingSentAt[conversationId] = now;
    realtime.emit('typing', {
      'space_id': spaceId,
      'channel_id': conversationId,
    });
  }
}
