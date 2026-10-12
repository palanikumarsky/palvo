import 'package:equatable/equatable.dart';
import 'package:palvo/features/profile/models/space.dart';

/// What an invite code resolves to, shown before the user asks to join.
class SpaceInvite extends Equatable {
  final String code;
  final Space space;
  final String invitedBy;
  final DateTime expiresAt;

  const SpaceInvite({
    required this.code,
    required this.space,
    required this.invitedBy,
    required this.expiresAt,
  });

  @override
  List<Object?> get props => [code, space, invitedBy, expiresAt];
}
