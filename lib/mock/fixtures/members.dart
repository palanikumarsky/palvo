import 'package:palvo/features/members/models/invite_code.dart';
import 'package:palvo/features/members/models/join_request.dart';
import 'package:palvo/features/members/models/space_member.dart';

/// The signed-in mock user (see users.dart).
const String mockCurrentUserId = '81f0a3ad-9899-47fb-8e5b-e7c08fddc808';

// Shaped like the members API response so parsing is exercised too.
const List<Map<String, dynamic>> _membersJson = [
  {
    'user_id': 'a0000000-0000-4000-8000-000000000011',
    'name': 'Anita Rao',
    'role': 'owner',
  },
  {'user_id': mockCurrentUserId, 'name': 'Ravi Kumar', 'role': 'admin'},
  {
    'user_id': 'a0000000-0000-4000-8000-000000000012',
    'name': 'Karthik S',
    'role': 'member',
  },
  {
    'user_id': 'a0000000-0000-4000-8000-000000000013',
    'name': 'John Mathew',
    'role': 'member',
  },
  {
    'user_id': 'a0000000-0000-4000-8000-000000000014',
    'name': 'Lakshmi P',
    'role': 'member',
  },
];

/// Members of a space. The same people everywhere, except the current user
/// takes [myRole] (and Anita steps down if that makes them the owner).
List<SpaceMember> mockMembers(String myRole) {
  return _membersJson.map((json) {
    final member = SpaceMember.fromJson(json);
    if (member.userId == mockCurrentUserId) {
      return SpaceMember.fromJson({...json, 'role': myRole});
    }
    if (myRole == 'owner' && json['role'] == 'owner') {
      return SpaceMember.fromJson({...json, 'role': 'admin'});
    }
    return member;
  }).toList();
}

List<JoinRequest> mockJoinRequests() {
  final now = DateTime.now().toUtc();
  return [
    {
      'id': 'r1',
      'user_id': 'a0000000-0000-4000-8000-000000000021',
      'name': 'Meena S',
      'email': 'meena.s@gmail.com',
      'requested_at': now
          .subtract(const Duration(minutes: 12))
          .toIso8601String(),
      'invite_label': 'Night nurses',
      'note': 'Agency nurse covering Ward 3 this month. Anita has my details.',
    },
    {
      'id': 'r2',
      'user_id': 'a0000000-0000-4000-8000-000000000022',
      'name': 'Deepa Iyer',
      'email': 'deepa@sunriseclinic.com',
      'requested_at': now.subtract(const Duration(hours: 1)).toIso8601String(),
      'invite_label': 'Front desk',
      'note': null,
    },
  ].map(JoinRequest.fromJson).toList();
}

/// Invite codes of a space: one active, one used, one expired.
List<InviteCode> mockInviteCodes() {
  final now = DateTime.now().toUtc();
  String at(Duration ago) => now.subtract(ago).toIso8601String();
  return [
    {
      'id': 'i1',
      'label': 'Night nurses',
      'last_four': 'P4H7',
      'created_at': at(const Duration(days: 1)),
      'expires_at': now
          .add(const Duration(days: 6, hours: 1))
          .toIso8601String(),
      'status': 'active',
    },
    {
      'id': 'i2',
      'label': 'Front desk',
      'last_four': 'J8LD',
      'created_at': at(const Duration(hours: 5)),
      'expires_at': now.add(const Duration(hours: 19)).toIso8601String(),
      'status': 'used',
      'used_by_name': 'Deepa Iyer',
      'used_at': at(const Duration(hours: 1)),
    },
    {
      'id': 'i3',
      'label': 'Pharmacy team',
      'last_four': 'X2MQ',
      'created_at': at(const Duration(days: 15)),
      'expires_at': at(const Duration(days: 8)),
      'status': 'expired',
    },
  ].map(InviteCode.fromJson).toList();
}
