import 'package:palvo/features/home/models/channel.dart';
import 'package:palvo/mock/fixtures/members.dart';

// Shaped like the channels API response so parsing is exercised too.
const List<Map<String, dynamic>> _channelsJson = [
  {'id': 'c1', 'name': 'general'},
  {
    'id': 'c2',
    'name': 'announcements',
    'admins_only_post': true,
    'unread_count': 1,
  },
  {'id': 'c3', 'name': 'night-shift', 'unread_count': 3},
  {
    'id': 'c4',
    'name': 'admins',
    'is_private': true,
    'member_ids': [
      mockCurrentUserId,
      'a0000000-0000-4000-8000-000000000011', // Anita Rao
    ],
  },
  {
    // Private and without the current user, so it never shows in the list.
    'id': 'c5',
    'name': 'payroll',
    'is_private': true,
    'member_ids': ['a0000000-0000-4000-8000-000000000011'],
  },
];

List<Channel> mockChannels() => _channelsJson.map(Channel.fromJson).toList();
