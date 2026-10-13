import 'package:palvo/features/channel/models/channel_message.dart';
import 'package:palvo/features/home/models/channel.dart';
import 'package:palvo/features/home/models/direct_message.dart';
import 'package:palvo/features/members/models/invite_code.dart';
import 'package:palvo/features/members/models/join_request.dart';
import 'package:palvo/features/members/models/space_member.dart';
import 'package:palvo/core/errors/spaces_exception.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/profile/models/space.dart';
import 'package:palvo/features/profile/models/space_invite.dart';

/// Real backend implementation. Placeholder until the API exists.
///
/// TODO: call the spaces endpoints and map errors to [SpacesException].
class DioSpacesRepository implements SpacesRepository {
  @override
  Future<List<Space>> getMySpaces() {
    throw const SpacesException('Spaces are not available yet');
  }

  @override
  Future<Space> createSpace({
    required String name,
    required String type,
    String? allowedEmailDomain,
  }) {
    throw const SpacesException('Creating spaces is not available yet');
  }

  @override
  Future<SpaceInvite> lookupInvite(String code) {
    throw const SpacesException('Invites are not available yet');
  }

  @override
  Future<Space> requestToJoin({required String code, String? note}) {
    throw const SpacesException('Invites are not available yet');
  }

  static const _membersUnavailable = SpacesException(
    'Members are not available yet',
  );

  @override
  Future<List<SpaceMember>> getMembers(String spaceId) =>
      throw _membersUnavailable;

  @override
  Future<List<JoinRequest>> getJoinRequests(String spaceId) =>
      throw _membersUnavailable;

  @override
  Future<SpaceMember> verifyRequest(String spaceId, String requestId) =>
      throw _membersUnavailable;

  @override
  Future<void> declineRequest(String spaceId, String requestId) =>
      throw _membersUnavailable;

  @override
  Future<SpaceMember> setMemberRole(
    String spaceId,
    String userId,
    SpaceRole role,
  ) => throw _membersUnavailable;

  @override
  Future<void> removeMember(String spaceId, String userId) =>
      throw _membersUnavailable;

  @override
  Future<List<InviteCode>> getInvites(String spaceId) =>
      throw _membersUnavailable;

  @override
  Future<InviteCode> createInvite(
    String spaceId, {
    required String label,
    required Duration expiresIn,
  }) => throw _membersUnavailable;

  @override
  Future<InviteCode> revokeInvite(String spaceId, String inviteId) =>
      throw _membersUnavailable;

  static const _channelsUnavailable = SpacesException(
    'Channels are not available yet',
  );

  @override
  Future<List<Channel>> getChannels(String spaceId) =>
      throw _channelsUnavailable;

  @override
  Future<Channel> createChannel(
    String spaceId, {
    required String name,
    required bool isPrivate,
    required bool adminsOnlyPost,
    List<String> memberIds = const [],
  }) => throw _channelsUnavailable;

  @override
  Future<List<DirectMessage>> getDirectMessages() =>
      throw const SpacesException('Messages are not available yet');

  @override
  Future<DirectMessage> openDirectMessage(String spaceId, String userId) =>
      throw const SpacesException('Messages are not available yet');

  @override
  Future<MessagePage> getMessages(
    String spaceId,
    String conversationId, {
    String? before,
    int limit = 30,
  }) => throw _channelsUnavailable;

  @override
  Future<ChannelMessage> sendMessage(
    String spaceId,
    String conversationId,
    String text,
  ) => throw _channelsUnavailable;

  @override
  Future<void> markRead(String spaceId, String conversationId) =>
      throw _channelsUnavailable;

  // TODO: subscribe over the realtime connection.
  @override
  Stream<List<String>> typingIn(String spaceId, String conversationId) =>
      const Stream.empty();
}
