import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum SpaceRole {
  owner,
  admin,
  member,
  unknown;

  static SpaceRole fromJson(String? value) => SpaceRole.values.firstWhere(
    (role) => role.name == value,
    orElse: () => SpaceRole.unknown,
  );
}

enum SpaceStatus {
  verified,
  pending,
  unknown;

  static SpaceStatus fromJson(String? value) => SpaceStatus.values.firstWhere(
    (status) => status.name == value,
    orElse: () => SpaceStatus.unknown,
  );
}

/// A space the current user belongs to, as returned by the spaces list API.
class Space extends Equatable {
  final String id;
  final String name;
  final String slug;
  final String type;
  final String? template;
  final String? allowedEmailDomain;
  final String plan;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SpaceRole role;
  final SpaceStatus status;

  const Space({
    required this.id,
    required this.name,
    required this.slug,
    required this.type,
    this.template,
    this.allowedEmailDomain,
    required this.plan,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    required this.role,
    required this.status,
  });

  factory Space.fromJson(Map<String, dynamic> json) {
    return Space(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      type: json['type'] as String,
      template: json['template'] as String?,
      allowedEmailDomain: json['allowed_email_domain'] as String?,
      plan: json['plan'] as String,
      createdBy: json['created_by'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      role: SpaceRole.fromJson(json['role'] as String?),
      status: SpaceStatus.fromJson(json['status'] as String?),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'slug': slug,
    'type': type,
    'template': template,
    'allowed_email_domain': allowedEmailDomain,
    'plan': plan,
    'created_by': createdBy,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'role': role.name,
    'status': status.name,
  };

  String get initial =>
      name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();

  static const _avatarColors = [
    Color(0xFF4F46E5), // indigo
    Color(0xFF2D679D), // blue
    Color(0xFFB45A1F), // amber brown
    Color(0xFF0F766E), // teal
    Color(0xFFBE185D), // pink
    Color(0xFF7C3AED), // violet
  ];

  /// The API has no color, so derive a stable one from the id.
  Color get color =>
      _avatarColors[id.codeUnits.fold(0, (a, b) => a + b) %
          _avatarColors.length];

  @override
  List<Object?> get props => [
    id,
    name,
    slug,
    type,
    template,
    allowedEmailDomain,
    plan,
    createdBy,
    createdAt,
    updatedAt,
    role,
    status,
  ];
}
