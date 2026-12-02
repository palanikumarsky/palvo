import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/theme/avatar_colors.dart';

/// Someone who used an invite code and is waiting for an admin to verify them.
class JoinRequest extends Equatable {
  final String id;
  final String userId;
  final String name;
  final String email;
  final DateTime requestedAt;

  /// Label of the invite code they used, e.g. "Night nurses".
  final String? inviteLabel;
  final String? note;

  const JoinRequest({
    required this.id,
    required this.userId,
    required this.name,
    required this.email,
    required this.requestedAt,
    this.inviteLabel,
    this.note,
  });

  factory JoinRequest.fromJson(Map<String, dynamic> json) {
    return JoinRequest(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      requestedAt: DateTime.parse(json['requested_at'] as String),
      inviteLabel: json['invite_label'] as String?,
      note: json['note'] as String?,
    );
  }

  String get initial => initialOf(name);

  Color get color => avatarColorFor(userId);

  /// True when the space restricts to [domain] and this email is outside it.
  bool isOutsideDomain(String? domain) =>
      domain != null &&
      !email.toLowerCase().endsWith('@${domain.toLowerCase()}');

  @override
  List<Object?> get props => [
    id,
    userId,
    name,
    email,
    requestedAt,
    inviteLabel,
    note,
  ];
}
