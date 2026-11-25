@Tags(['unit'])
library;

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:palvo/core/realtime/realtime_connection.dart';
import 'package:palvo/features/channel/models/channel_message.dart';
import 'package:palvo/features/profile/data/dio_spaces_repository.dart';

/// Server events are pushed with [push]; client events land in [sent].
class _FakeRealtime implements RealtimeConnection {
  final _events = StreamController<RealtimeEvent>.broadcast();
  final _reconnected = StreamController<void>.broadcast();
  final List<(String, Map<String, dynamic>)> sent = [];

  void push(String name, Map<String, dynamic> data) =>
      _events.add(RealtimeEvent(name, data));

  @override
  Stream<RealtimeEvent> get events => _events.stream;

  @override
  Stream<void> get reconnected => _reconnected.stream;

  @override
  void emit(String event, Map<String, dynamic> data) => sent.add((event, data));

  @override
  void close() {}
}

const _me = 'user-me';

Map<String, dynamic> _user(String id, String name) => {
  'id': id,
  'name': name,
  'avatar_url': null,
};

Map<String, dynamic> _message(
  String id, {
  String channel = 'c1',
  String body = 'hi',
  String? parentId,
  String? deletedAt,
}) => {
  'id': id,
  'seq': 1,
  'space_id': 's1',
  'channel_id': channel,
  'sender': _user('u2', 'Meena'),
  'body': deletedAt == null ? body : null,
  'created_at': '2026-10-14T09:00:00Z',
  'edited_at': null,
  'deleted_at': deletedAt,
  'parent_id': parentId,
  'reply_count': 0,
  'last_reply_at': null,
  'reply_participants': <Object>[],
};

(DioSpacesRepository, _FakeRealtime) _build() {
  final realtime = _FakeRealtime();
  final repo = DioSpacesRepository(
    Dio(),
    currentUserId: _me,
    realtime: realtime,
  );
  return (repo, realtime);
}

void main() {
  test(
    'messageChangesIn maps message and thread events for one channel',
    () async {
      final (repo, realtime) = _build();
      final changes = <MessageChange>[];
      final sub = repo.messageChangesIn('s1', 'c1').listen(changes.add);

      realtime
        ..push('message:new', _message('m1'))
        ..push('message:new', _message('m2', channel: 'other'))
        // Replies stay in their thread.
        ..push('message:new', _message('r1', parentId: 'm1'))
        ..push('message:updated', _message('m1', body: 'edited'))
        ..push(
          'message:deleted',
          _message('m1', deletedAt: '2026-10-14T09:05:00Z'),
        )
        ..push('thread:updated', {
          'space_id': 's1',
          'channel_id': 'c1',
          'message_id': 'm1',
          'reply_count': 1,
          'last_reply_at': '2026-10-14T09:01:00Z',
          'reply_participants': [_user('u3', 'Ravi')],
        });
      await pumpEventQueue();

      expect(changes, hasLength(4));
      expect((changes[0] as MessageAdded).message.text, 'hi');
      expect((changes[1] as MessageEdited).message.text, 'edited');
      expect((changes[2] as MessageEdited).message.deleted, isTrue);
      final thread = changes[3] as ThreadChanged;
      expect(thread.messageId, 'm1');
      expect(thread.replyCount, 1);
      expect(thread.replyAuthorNames, ['Ravi']);
      await sub.cancel();
    },
  );

  test('conversationActivity reports messages and my own reads', () async {
    final (repo, realtime) = _build();
    final ids = <String>[];
    final sub = repo.conversationActivity.listen(ids.add);

    realtime
      ..push('message:new', _message('m1', channel: 'dm1'))
      // Replies don't change previews or unread counts.
      ..push('message:new', _message('r1', channel: 'dm1', parentId: 'm1'))
      ..push('channel:read', {'channel_id': 'c1', 'user_id': 'someone-else'})
      ..push('channel:read', {'channel_id': 'c2', 'user_id': _me})
      ..push('typing', {'channel_id': 'c3', 'user': _user('u2', 'Meena')});
    await pumpEventQueue();

    expect(ids, ['dm1', 'c2']);
    await sub.cancel();
  });

  test(
    'threadChangesIn maps replies, parent edits and thread updates',
    () async {
      final (repo, realtime) = _build();
      final changes = <MessageChange>[];
      final sub = repo.threadChangesIn('s1', 'c1', 'm1').listen(changes.add);

      realtime
        ..push('message:new', _message('r1', parentId: 'm1'))
        // Another thread, a top-level message, and another channel.
        ..push('message:new', _message('r2', parentId: 'm9'))
        ..push('message:new', _message('m2'))
        ..push('message:new', _message('r3', channel: 'c2', parentId: 'm1'))
        ..push('message:updated', _message('r1', parentId: 'm1', body: 'fixed'))
        ..push('message:updated', _message('m1', body: 'parent edited'))
        ..push('thread:updated', {
          'space_id': 's1',
          'channel_id': 'c1',
          'message_id': 'm1',
          'reply_count': 1,
          'last_reply_at': '2026-10-14T09:01:00Z',
          'reply_participants': [_user('u2', 'Meena')],
        })
        ..push('thread:updated', {
          'channel_id': 'c1',
          'message_id': 'm9',
          'reply_count': 4,
        });
      await pumpEventQueue();

      expect(changes, hasLength(4));
      final added = (changes[0] as MessageAdded).message;
      expect((added.id, added.parentId), ('r1', 'm1'));
      expect((changes[1] as MessageEdited).message.text, 'fixed');
      expect((changes[2] as MessageEdited).message.text, 'parent edited');
      expect((changes[3] as ThreadChanged).replyCount, 1);
      await sub.cancel();
    },
  );

  test('threadActivity fires for replies and thread updates only', () async {
    final (repo, realtime) = _build();
    var count = 0;
    final sub = repo.threadActivity.listen((_) => count++);

    realtime
      ..push('message:new', _message('m1'))
      ..push('message:new', _message('r1', parentId: 'm1'))
      ..push('message:deleted', _message('r1', parentId: 'm1'))
      ..push('thread:updated', {'channel_id': 'c1', 'message_id': 'm1'})
      ..push('typing', {'channel_id': 'c1', 'user': _user('u2', 'Meena')});
    await pumpEventQueue();

    expect(count, 3);
    await sub.cancel();
  });

  testWidgets('typingIn shows others until they post or go quiet', (
    tester,
  ) async {
    final (repo, realtime) = _build();
    final seen = <List<String>>[];
    final sub = repo.typingIn('s1', 'c1').listen(seen.add);

    realtime
      ..push('typing', {'channel_id': 'c1', 'user': _user(_me, 'Me')})
      ..push('typing', {'channel_id': 'c1', 'user': _user('u2', 'Meena')})
      ..push('typing', {'channel_id': 'c1', 'user': _user('u3', 'Ravi')});
    await tester.pump();
    expect(seen.last, ['Meena', 'Ravi']);

    // Meena's message arrives: she's done.
    realtime.push('message:new', _message('m1'));
    await tester.pump();
    expect(seen.last, ['Ravi']);

    await tester.pump(DioSpacesRepository.typingTimeout);
    expect(seen.last, isEmpty);
    await tester.runAsync(sub.cancel);
  });

  test('sendTyping is throttled per conversation', () {
    final (repo, realtime) = _build();

    repo
      ..sendTyping('s1', 'c1')
      ..sendTyping('s1', 'c1')
      ..sendTyping('s1', 'c2');

    expect(
      [for (final (event, _) in realtime.sent) event],
      ['typing', 'typing'],
    );
    expect(
      [for (final (_, data) in realtime.sent) data],
      [
        {'space_id': 's1', 'channel_id': 'c1'},
        {'space_id': 's1', 'channel_id': 'c2'},
      ],
    );
  });
}
