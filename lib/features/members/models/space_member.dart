import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/theme/avatar_colors.dart';
import 'package:palvo/features/profile/models/space.dart';

/// A verified member of a space.
class SpaceMember extends Equatable {
  final String userId;
  final String name;
  final SpaceRole role;

  const SpaceMember({
    required this.userId,
    required this.name,
    required this.role,
  });

  factory SpaceMember.fromJson(Map<String, dynamic> json) {
    return SpaceMember(
      userId: json['user_id'] as String,
      name: json['name'] as String,
      role: SpaceRole.fromJson(json['role'] as String?),
    );
  }

  bool get isAdmin => role == SpaceRole.owner || role == SpaceRole.admin;

  String get initial => initialOf(name);

  Color get color => avatarColorFor(userId);

  SpaceMember copyWith({SpaceRole? role}) =>
      SpaceMember(userId: userId, name: name, role: role ?? this.role);

  @override
  List<Object?> get props => [userId, name, role];
}
