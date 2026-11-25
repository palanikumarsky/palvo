@Tags(['unit'])
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:palvo/core/errors/spaces_exception.dart';
import 'package:palvo/features/members/models/invite_code.dart';
import 'package:palvo/features/profile/data/dio_spaces_repository.dart';
import 'package:palvo/features/profile/models/space.dart';

/// Routes `METHOD path` to a JSON body; records every request.
class _FakeApi implements HttpClientAdapter {
  final Map<String, Object?> routes;
  final List<RequestOptions> requests = [];

  _FakeApi(this.routes);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final key = '${options.method} ${options.path}';
    if (!routes.containsKey(key)) {
      return _json(404, {
        'error': {'code': 'not_found', 'message': 'Not found'},
      });
    }
    final body = routes[key];
    return body is ResponseBody ? body : _json(200, body);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(int status, Object? body) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

const _me = 'user-me';
const _peer = {'id': 'user-2', 'name': 'Asha', 'avatar_url': null};

Map<String, dynamic> _space(String id, String name) => {
  'id': id,
  'name': name,
  'slug': name.toLowerCase(),
  'type': 'organization',
  'template': null,
  'allowed_email_domain': null,
  'plan': 'free',
  'created_by': _me,
  'created_at': '2026-10-01T09:00:00Z',
  'updated_at': '2026-10-01T09:00:00Z',
  'role': 'owner',
  'status': 'verified',
};

Map<String, dynamic> _message(
  String id,
  String createdAt, {
  Object? sender,
  String? parentId,
  int seq = 1,
}) => {
  'id': id,
  'seq': seq,
  'space_id': 's1',
  'channel_id': 'c1',
  'sender': sender ?? _peer,
  'body': 'hi $id',
  'created_at': createdAt,
  'edited_at': null,
  'deleted_at': null,
  'parent_id': parentId,
  'reply_count': 0,
  'last_reply_at': null,
  'reply_participants': [],
};

Map<String, dynamic> _member(String id, String userId, String status) => {
  'id': id,
  'space_id': 's1',
  'user': {
    'id': userId,
    'email': '$userId@palvo.com',
    'name': 'Name $userId',
    'avatar_url': null,
  },
  'role': 'member',
  'status': status,
  'invited_by': null,
  'verified_by': null,
  'verified_at': null,
  'created_at': '2026-10-01T09:00:00Z',
  'requested_at': '2026-10-02T09:00:00Z',
  'join_note': 'From the night shift',
  'invite_id': null,
  'invite_label': 'Night nurses',
  'outside_domain': false,
  'email_domain_mismatch': false,
};

(DioSpacesRepository, _FakeApi) _build(Map<String, Object?> routes) {
  final api = _FakeApi(routes);
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api/v1'))
    ..httpClientAdapter = api;
  return (DioSpacesRepository(dio, currentUserId: _me), api);
}

void main() {
  test('getMySpaces reads /me/spaces', () async {
    final (repo, _) = _build({
      'GET /me/spaces': [_space('s1', 'Clinic')],
    });
    final spaces = await repo.getMySpaces();
    expect(spaces.single.name, 'Clinic');
    expect(spaces.single.role, SpaceRole.owner);
    expect(spaces.single.status, SpaceStatus.verified);
  });

  test('API errors become SpacesException with the code', () async {
    final (repo, _) = _build({
      'POST /spaces/s1/channels': _json(409, {
        'error': {
          'code': 'channel_name_taken',
          'message': '#general already exists in this space',
        },
      }),
    });
    await expectLater(
      repo.createChannel(
        's1',
        name: 'general',
        isPrivate: false,
        adminsOnlyPost: false,
      ),
      throwsA(
        isA<SpacesException>()
            .having((e) => e.code, 'code', 'channel_name_taken')
            .having(
              (e) => e.message,
              'message',
              '#general already exists in this space',
            ),
      ),
    );
  });

  test('getChannels leaves out DMs and maps admin_only_posting', () async {
    final (repo, _) = _build({
      'GET /spaces/s1/channels': [
        {
          'id': 'c1',
          'space_id': 's1',
          'name': 'general',
          'is_private': false,
          'is_direct': false,
          'admin_only_posting': true,
          'created_by': _me,
          'created_at': '2026-10-01T09:00:00Z',
          'unread_count': 3,
        },
        {
          'id': 'c2',
          'space_id': 's1',
          'name': 'dm',
          'is_private': true,
          'is_direct': true,
          'admin_only_posting': false,
          'created_by': _me,
          'created_at': '2026-10-01T09:00:00Z',
        },
      ],
    });
    final channels = await repo.getChannels('s1');
    expect(channels.single.name, 'general');
    expect(channels.single.adminsOnlyPost, isTrue);
    expect(channels.single.unreadCount, 3);
  });

  test('getDirectMessages combines every space, newest first', () async {
    Map<String, dynamic> dm(
      String id,
      String spaceId,
      String at,
      String from,
    ) => {
      'id': id,
      'space_id': spaceId,
      'name': 'dm',
      'is_private': true,
      'is_direct': true,
      'admin_only_posting': false,
      'created_by': _me,
      'created_at': '2026-10-01T09:00:00Z',
      'dm_peer': _peer,
      'unread_count': 1,
      'last_message': {
        'id': 'm-$id',
        'sender': {'id': from, 'name': 'x', 'avatar_url': null},
        'body_preview': 'hello',
        'created_at': at,
      },
    };
    final (repo, _) = _build({
      'GET /me/spaces': [_space('s1', 'A'), _space('s2', 'B')],
      'GET /spaces/s1/dms': [dm('d1', 's1', '2026-10-10T09:00:00Z', _me)],
      'GET /spaces/s2/dms': [dm('d2', 's2', '2026-10-12T09:00:00Z', 'user-2')],
    });

    final dms = await repo.getDirectMessages();

    expect(dms.map((d) => d.id), ['d2', 'd1']);
    expect(dms.last.lastMessageFromMe, isTrue);
    expect(dms.first.lastMessageFromMe, isFalse);
    expect(dms.first.name, 'Asha');
    expect(dms.first.userId, 'user-2');
  });

  group('getMessages', () {
    test(
      'oldest first, pages with the cursor, finds the read marker',
      () async {
        final (repo, api) = _build({
          'GET /spaces/s1/channels/c1/messages': {
            // Newest first, as the API sends them.
            'items': [
              _message('m3', '2026-10-10T09:03:00Z'),
              _message('m2', '2026-10-10T09:02:00Z'),
            ],
            'next_cursor': 'cursor-abc',
            'has_more': true,
          },
          'GET /spaces/s1/channels/c1': {'last_read_message_id': 'm2'},
        });

        final page = await repo.getMessages('s1', 'c1');

        expect(page.messages.map((m) => m.id), ['m2', 'm3']);
        expect(page.hasMore, isTrue);
        expect(page.lastReadAt, DateTime.utc(2026, 10, 10, 9, 2));

        await repo.getMessages('s1', 'c1', before: 'm2');
        expect(api.requests.last.queryParameters['before'], 'cursor-abc');
      },
    );

    test('markRead marks the newest loaded message', () async {
      final (repo, api) = _build({
        'GET /spaces/s1/channels/c1/messages': {
          'items': [_message('m3', '2026-10-10T09:03:00Z')],
          'next_cursor': null,
          'has_more': false,
        },
        'GET /spaces/s1/channels/c1': {'last_read_message_id': null},
        'POST /spaces/s1/channels/c1/read': {},
      });

      await repo.getMessages('s1', 'c1');
      await repo.markRead('s1', 'c1');

      expect(api.requests.last.data, {'message_id': 'm3'});
    });
  });

  group('threads', () {
    test('getThread shows replies by time, not by seq', () async {
      final (repo, api) = _build({
        'GET /spaces/s1/channels/c1/messages/p1/replies': {
          'parent': _message('p1', '2026-10-10T09:00:00Z'),
          // By seq: r1 was edited after r2 was sent, so it comes last.
          'items': [
            _message('r2', '2026-10-10T09:02:00Z', parentId: 'p1', seq: 5),
            _message('r1', '2026-10-10T09:01:00Z', parentId: 'p1', seq: 7),
          ],
          'has_more': false,
          'next_after_seq': 7,
        },
      });

      final thread = await repo.getThread('s1', 'c1', 'p1');

      expect(thread.parent.id, 'p1');
      expect(thread.replies.map((r) => r.id), ['r1', 'r2']);
      expect(thread.replies.first.parentId, 'p1');
      expect(thread.replies.first.seq, 7);
      expect(api.requests.single.queryParameters['after_seq'], 0);
    });

    test('sendReply posts with parent_id', () async {
      final (repo, api) = _build({
        'POST /spaces/s1/channels/c1/messages': _message(
          'r1',
          '2026-10-10T09:01:00Z',
          parentId: 'p1',
        ),
      });

      final reply = await repo.sendReply('s1', 'c1', 'p1', 'On it');

      expect(api.requests.single.data, {'body': 'On it', 'parent_id': 'p1'});
      expect(reply.parentId, 'p1');
    });

    test('markThreadRead sends the seq and reads the follow state', () async {
      final (repo, api) = _build({
        'POST /spaces/s1/threads/p1/read': {
          'space_id': 's1',
          'channel_id': 'c1',
          'message_id': 'p1',
          'following': true,
          'last_read_reply_seq': 9,
          'unread_replies': 0,
        },
      });

      final state = await repo.markThreadRead('s1', 'p1', 9);

      expect(api.requests.single.data, {'last_read_reply_seq': 9});
      expect(state.following, isTrue);
      expect(state.unreadReplies, 0);
    });

    test('getThreads combines every space, most recent reply first', () async {
      Map<String, dynamic> thread(String id, String lastReplyAt, int unread) =>
          {
            'parent': {
              ..._message(id, '2026-10-10T08:00:00Z'),
              'reply_count': 2,
              'last_reply_at': lastReplyAt,
            },
            'latest_replies': [
              _message('$id-r', lastReplyAt, parentId: id, sender: _peer),
            ],
            'unread_replies': unread,
            'last_read_reply_seq': 1,
            'channel': {'id': 'c1', 'name': 'general', 'is_direct': false},
          };
      final (repo, _) = _build({
        'GET /me/spaces': [_space('s1', 'One'), _space('s2', 'Two')],
        'GET /spaces/s1/threads': {
          'items': [thread('p1', '2026-10-10T09:00:00Z', 0)],
          'next_cursor': null,
        },
        'GET /spaces/s2/threads': {
          'items': [thread('p2', '2026-10-10T10:00:00Z', 3)],
          'next_cursor': null,
        },
      });

      final threads = await repo.getThreads();

      expect(threads.map((t) => t.parent.id), ['p2', 'p1']);
      expect(threads.first.spaceId, 's2');
      expect(threads.first.unreadReplies, 3);
      expect(threads.first.channelName, 'general');
      expect(threads.first.latestReplies.single.text, 'hi p2-r');
    });
  });

  test('removeMember deletes by membership id, not user id', () async {
    final (repo, api) = _build({
      'GET /spaces/s1/members': [_member('mem-9', 'user-2', 'verified')],
      'DELETE /spaces/s1/members/mem-9': ResponseBody.fromString('', 204),
    });

    await repo.removeMember('s1', 'user-2');

    expect(api.requests.last.method, 'DELETE');
    expect(api.requests.last.path, '/spaces/s1/members/mem-9');
  });

  test('getJoinRequests reads pending members', () async {
    final (repo, api) = _build({
      'GET /spaces/s1/members': [_member('mem-5', 'user-3', 'pending')],
    });

    final requests = await repo.getJoinRequests('s1');

    expect(api.requests.single.queryParameters, {'status': 'pending'});
    expect(requests.single.id, 'mem-5');
    expect(requests.single.note, 'From the night shift');
    expect(requests.single.inviteLabel, 'Night nurses');
  });

  group('invites', () {
    test(
      'createInvite sends an API expiry choice and keeps the code',
      () async {
        final (repo, api) = _build({
          'POST /spaces/s1/invites': {
            'id': 'inv1',
            'code': '7FK2X9QMTP4H',
            'code_display': '7FK2-X9QM-TP4H',
            'url': 'https://web/invite/7FK2X9QMTP4H',
            'label': 'Ravi',
            'expires_at': '2026-10-21T09:00:00Z',
          },
        });

        final invite = await repo.createInvite(
          's1',
          label: 'Ravi',
          expiresIn: const Duration(days: 7),
        );

        expect(api.requests.single.data, {'label': 'Ravi', 'expires_in': '7d'});
        expect(invite.code, '7FK2X9QMTP4H');
        expect(invite.lastFour, 'TP4H');
        expect(invite.status, InviteStatus.active);
      },
    );

    test('an unused invite is active', () async {
      final (repo, _) = _build({
        'GET /spaces/s1/invites': [
          {
            'id': 'inv1',
            'label': null,
            'code_hint': 'TP4H',
            'status': 'unused',
            'expires_at': '2026-10-21T09:00:00Z',
            'created_at': '2026-10-14T09:00:00Z',
            'created_by': _peer,
            'used_by': null,
            'used_at': null,
          },
        ],
      });

      final invite = (await repo.getInvites('s1')).single;

      expect(invite.status, InviteStatus.active);
      expect(invite.label, '');
    });

    test(
      'requestToJoin describes the space from the looked-up invite',
      () async {
        final (repo, _) = _build({
          'GET /invites/CODE': {
            'space': {'name': 'Clinic', 'type': 'organization'},
            'invited_by': {'name': 'Asha'},
            'expires_at': '2026-10-21T09:00:00Z',
          },
          'POST /invites/CODE/accept': {
            'space_id': 's9',
            'member_id': 'mem-1',
            'status': 'pending',
            'outside_domain': false,
          },
        });

        final invite = await repo.lookupInvite('CODE');
        final space = await repo.requestToJoin(code: 'CODE');

        expect(invite.space.name, 'Clinic');
        expect(invite.invitedBy, 'Asha');
        expect(space.id, 's9');
        expect(space.name, 'Clinic');
        expect(space.status, SpaceStatus.pending);
      },
    );
  });
}
