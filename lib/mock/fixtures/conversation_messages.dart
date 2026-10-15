import 'package:palvo/features/channel/models/channel_message.dart';
import 'package:palvo/mock/fixtures/members.dart';

const _anita = ('a0000000-0000-4000-8000-000000000011', 'Anita Rao');
const _ravi = (mockCurrentUserId, 'Ravi Kumar');
const _karthik = ('a0000000-0000-4000-8000-000000000012', 'Karthik S');
const _john = ('a0000000-0000-4000-8000-000000000013', 'John Mathew');
const _lakshmi = ('a0000000-0000-4000-8000-000000000014', 'Lakshmi P');

const _people = [_anita, _ravi, _karthik, _john, _lakshmi];

const _chatter = [
  'Morning all, handover notes are in the folder.',
  'Ward 2 needs an extra pair of hands after 6.',
  'Pharmacy delivery is running late today.',
  'Thanks, got it.',
  'Can someone check the oxygen stock in store B?',
  'Done, we have enough till Monday.',
  'Reminder: fire drill on Thursday at 3 PM.',
  'Who has the spare keys for the supply room?',
  'Left them at the front desk.',
  'New patient in bed 14, notes updated.',
  'Coffee machine on floor 2 is fixed!',
  'Please sign the attendance sheet before leaving.',
];

/// Older, made-up history so there's something to page through: [count]
/// messages ending [endBefore], one every 47 minutes, oldest first.
List<ChannelMessage> _history(String prefix, DateTime endBefore, int count) {
  return [
    for (var i = count; i >= 1; i--)
      ChannelMessage(
        id: '$prefix-h$i',
        authorId: _people[i % _people.length].$1,
        authorName: _people[i % _people.length].$2,
        text: _chatter[i % _chatter.length],
        sentAt: endBefore.subtract(Duration(minutes: 47 * i)).toUtc(),
      ),
  ];
}

const _prakash = ('a0000000-0000-4000-8000-000000000031', 'Prakash N');

/// A conversation's messages (channel or DM), oldest first, and when the user
/// last read it. DM times line up with the previews in direct_messages.dart.
(List<ChannelMessage>, DateTime?) mockConversationMessages(
  String conversationId,
) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  String at(int hour, int minute) => today
      .add(Duration(hours: hour, minutes: minute))
      .toUtc()
      .toIso8601String();
  final yesterdayEvening = today.subtract(const Duration(hours: 4));

  ChannelMessage say(
    String id,
    (String, String) who,
    String? text,
    DateTime sentAt, {
    bool deleted = false,
  }) => ChannelMessage(
    id: id,
    authorId: who.$1,
    authorName: who.$2,
    text: deleted ? null : text,
    deleted: deleted,
    sentAt: sentAt.toUtc(),
  );
  DateTime todayAt(int hour, int minute) =>
      today.add(Duration(hours: hour, minutes: minute));

  switch (conversationId) {
    case 'c3': // night-shift: the conversation from the design
      return (
        [
          ..._history('c3', yesterdayEvening, 45),
          ...[
            {
              'id': 'c3-1',
              'author_id': _anita.$1,
              'author_name': _anita.$2,
              'text':
                  'October shift roster is up on the board. Please check your '
                  'Friday slots.',
              'sent_at': at(8, 2),
              'thread': {
                'reply_count': 3,
                'last_reply_at': at(8, 31),
                'recent_repliers': [
                  {'id': _anita.$1, 'name': _anita.$2},
                  {'id': _karthik.$1, 'name': _karthik.$2},
                  {'id': _ravi.$1, 'name': _ravi.$2},
                ],
              },
            },
            {
              'id': 'c3-2',
              'author_id': _karthik.$1,
              'author_name': _karthik.$2,
              'text': 'Swapped with Meena for Thursday, already updated.',
              'sent_at': at(8, 15),
              'edited': true,
            },
            {
              'id': 'c3-3',
              'author_id': _john.$1,
              'author_name': _john.$2,
              'text': null,
              'sent_at': at(8, 40),
              'deleted': true,
            },
            {
              'id': 'c3-4',
              'author_id': _ravi.$1,
              'author_name': _ravi.$2,
              'text':
                  'I can cover Friday night if someone takes my Sunday '
                  'morning.',
              'sent_at': at(9, 20),
            },
          ].map(ChannelMessage.fromJson),
        ],
        today.add(const Duration(hours: 9)),
      );
    case 'c2': // announcements: one unread
      return (
        [
          ..._history('c2', yesterdayEvening, 6),
          ChannelMessage.fromJson({
            'id': 'c2-1',
            'author_id': _anita.$1,
            'author_name': _anita.$2,
            'text': 'Clinic closes early on Friday for the staff meeting.',
            'sent_at': at(7, 45),
          }),
        ],
        today.add(const Duration(hours: 7)),
      );
    case 'c1':
    case 'c4':
      return (
        _history(conversationId, today.add(const Duration(hours: 9)), 12),
        now,
      );

    // DMs
    case 'd1': // Anita, one unread
      return (
        [
          say(
            'd1-1',
            _anita,
            'Thanks for covering last week!',
            today.subtract(const Duration(days: 2, hours: -17)),
          ),
          say(
            'd1-2',
            _ravi,
            'No problem 🙂',
            today.subtract(const Duration(days: 2, hours: -17, minutes: -5)),
          ),
          say('d1-3', _anita, 'Can you cover Friday?', todayAt(9, 20)),
        ],
        todayAt(9, 0),
      );
    case 'd2': // Karthik, you replied last
      return (
        [
          say(
            'd2-1',
            _karthik,
            'Can I swap Thursday with Meena?',
            todayAt(8, 35),
          ),
          say('d2-2', _ravi, 'Sounds good', todayAt(8, 40)),
        ],
        now,
      );
    case 'd3': // John, last message deleted
      final sent = today.subtract(const Duration(days: 3, hours: -14));
      return (
        [
          say(
            'd3-1',
            _john,
            'Are you on the rota this weekend?',
            sent.subtract(const Duration(minutes: 10)),
          ),
          say('d3-2', _john, null, sent, deleted: true),
        ],
        now,
      );
    case 'd5': // Prakash in Green Park
      return (
        [
          say(
            'd5-1',
            _prakash,
            'Water tank cleaning is on Sunday',
            today.subtract(const Duration(days: 5, hours: -18)),
          ),
        ],
        now,
      );
    default: // conversations started this session start empty
      return (const [], now);
  }
}

/// The replies in [parentId]'s thread, oldest first, and the `seq` the user
/// has read up to (null when they don't follow it). Lines up with the thread
/// summaries above.
(List<ChannelMessage>, int?) mockThreadReplies(String parentId) {
  final today = DateTime.now();
  DateTime at(int hour, int minute) =>
      DateTime(today.year, today.month, today.day, hour, minute).toUtc();
  ChannelMessage reply(
    int seq,
    (String, String) who,
    String text,
    DateTime sentAt,
  ) => ChannelMessage(
    id: '$parentId-r$seq',
    parentId: parentId,
    seq: seq,
    authorId: who.$1,
    authorName: who.$2,
    text: text,
    sentAt: sentAt,
  );

  switch (parentId) {
    case 'c3-1': // Ravi replied first; Karthik and Anita are unread.
      return (
        [
          reply(
            1,
            _ravi,
            'Friday works for me, I can take the late slot.',
            at(8, 10),
          ),
          reply(
            2,
            _karthik,
            "I'm off Friday, can do Saturday instead.",
            at(8, 18),
          ),
          reply(3, _anita, 'Thanks both, updating the board now.', at(8, 31)),
        ],
        1,
      );
    default:
      return (const [], null);
  }
}
