import 'package:equatable/equatable.dart';

/// An admin verified the user's request to join a space (the
/// `member_verified` socket event).
class MemberVerified extends Equatable {
  final String spaceId;
  final String spaceName;
  final String? generalChannelId;

  /// The admin's name, when the event carries it.
  final String? verifiedBy;

  const MemberVerified({
    required this.spaceId,
    required this.spaceName,
    this.generalChannelId,
    this.verifiedBy,
  });

  factory MemberVerified.fromJson(Map<String, dynamic> json) {
    // verified_by may be a name or a {id, name} object.
    final by = json['verified_by'];
    return MemberVerified(
      spaceId: json['space_id'] as String,
      spaceName: json['space_name'] as String? ?? '',
      generalChannelId: json['general_channel_id'] as String?,
      verifiedBy: switch (by) {
        String name => name,
        Map<String, dynamic> user => user['name'] as String?,
        _ => null,
      },
    );
  }

  @override
  List<Object?> get props => [spaceId, spaceName, generalChannelId, verifiedBy];
}
