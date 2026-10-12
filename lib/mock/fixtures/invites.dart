import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/features/profile/models/space_invite.dart';

/// Invite codes the mock accepts, without dashes.
SpaceInvite? mockInvite(String code) {
  final now = DateTime.now();
  final space = switch (code) {
    '7FK2X9QMTP4H' => Space(
      id: 'b1c2d3e4-0000-4000-8000-000000000005',
      name: 'Lakeview Dental',
      slug: 'lakeview-dental',
      type: 'organization',
      plan: 'free',
      createdBy: 'a0000000-0000-4000-8000-000000000001',
      createdAt: DateTime.utc(2026, 9, 1),
      updatedAt: DateTime.utc(2026, 9, 1),
      role: SpaceRole.member,
      status: SpaceStatus.pending,
    ),
    'GRNP4RKR3S1D' => Space(
      id: 'b1c2d3e4-0000-4000-8000-000000000006',
      name: 'Oak Street Book Club',
      slug: 'oak-street-book-club',
      type: 'community',
      plan: 'free',
      createdBy: 'a0000000-0000-4000-8000-000000000002',
      createdAt: DateTime.utc(2026, 8, 12),
      updatedAt: DateTime.utc(2026, 8, 12),
      role: SpaceRole.member,
      status: SpaceStatus.pending,
    ),
    _ => null,
  };
  if (space == null) return null;

  return SpaceInvite(
    code: code,
    space: space,
    invitedBy: code.startsWith('7') ? 'Anita Rao' : 'Karthik Raj',
    expiresAt: now.add(const Duration(hours: 23, minutes: 30)),
  );
}
