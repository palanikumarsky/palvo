import 'package:palvo/features/home/models/direct_message.dart';

const _sunrise = 'b1c2d3e4-0000-4000-8000-000000000002';
const _greenPark = 'b1c2d3e4-0000-4000-8000-000000000003';

/// Conversations across all of the user's spaces, shaped like the DMs API
/// response so parsing is exercised too. Times are relative to now.
List<DirectMessage> mockDirectMessages() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  String at(DateTime time) => time.toUtc().toIso8601String();

  return [
    {
      'id': 'd1',
      'space_id': _sunrise,
      'user_id': 'a0000000-0000-4000-8000-000000000011',
      'name': 'Anita Rao',
      'unread_count': 1,
      'last_message': {
        'text': 'Can you cover Friday?',
        'sent_at': at(today.add(const Duration(hours: 9, minutes: 20))),
      },
    },
    {
      'id': 'd2',
      'space_id': _sunrise,
      'user_id': 'a0000000-0000-4000-8000-000000000012',
      'name': 'Karthik S',
      'last_message': {
        'text': 'Sounds good',
        'from_me': true,
        'sent_at': at(today.add(const Duration(hours: 8, minutes: 40))),
      },
    },
    {
      'id': 'd3',
      'space_id': _sunrise,
      'user_id': 'a0000000-0000-4000-8000-000000000013',
      'name': 'John Mathew',
      'last_message': {
        'text': null,
        'deleted': true,
        'sent_at': at(today.subtract(const Duration(days: 3, hours: -14))),
      },
    },
    {
      'id': 'd4',
      'space_id': _sunrise,
      'user_id': 'a0000000-0000-4000-8000-000000000021',
      'name': 'Meena S',
      'last_message': null,
    },
    {
      'id': 'd5',
      'space_id': _greenPark,
      'user_id': 'a0000000-0000-4000-8000-000000000031',
      'name': 'Prakash N',
      'last_message': {
        'text': 'Water tank cleaning is on Sunday',
        'sent_at': at(today.subtract(const Duration(days: 5, hours: -18))),
      },
    },
  ].map(DirectMessage.fromJson).toList();
}
