import 'package:palvo/core/errors/spaces_exception.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'dart:math';

import 'package:palvo/core/utils/slug.dart';
import 'package:palvo/features/home/models/channel.dart';
import 'package:palvo/features/members/models/invite_code.dart';
import 'package:palvo/features/members/models/join_request.dart';
import 'package:palvo/features/members/models/space_member.dart';
import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/features/profile/models/space_invite.dart';
import 'package:palvo/mock/fixtures/channels.dart';
import 'package:palvo/mock/fixtures/invites.dart';
import 'package:palvo/mock/fixtures/members.dart';
import 'package:palvo/mock/mock_config.dart';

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
}
