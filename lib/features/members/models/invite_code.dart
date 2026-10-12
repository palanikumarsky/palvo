import 'package:equatable/equatable.dart';

enum InviteStatus {
  active,
  used,
  expired,
  revoked,
  unknown;

  static InviteStatus fromJson(String? value) => InviteStatus.values.firstWhere(
    (s) => s.name == value,
    orElse: () => InviteStatus.unknown,
  );
}

/// A single-use invite code, as an admin sees it in the invites list.
class InviteCode extends Equatable {
  final String id;
  final String label;

  /// The full code, e.g. 7FK2X9QMTP4H. Only returned when the code is
  /// created; it's never shown again.
  final String? code;

  /// Last four characters, to tell codes apart in the list.
  final String lastFour;
  final DateTime createdAt;
  final DateTime expiresAt;
  final InviteStatus status;
  final String? usedByName;
  final DateTime? usedAt;

  const InviteCode({
    required this.id,
    required this.label,
    this.code,
    required this.lastFour,
    required this.createdAt,
    required this.expiresAt,
    required this.status,
    this.usedByName,
    this.usedAt,
  });

  factory InviteCode.fromJson(Map<String, dynamic> json) {
    return InviteCode(
      id: json['id'] as String,
      label: json['label'] as String,
      code: json['code'] as String?,
      lastFour: json['last_four'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      expiresAt: DateTime.parse(json['expires_at'] as String),
      status: InviteStatus.fromJson(json['status'] as String?),
      usedByName: json['used_by_name'] as String?,
      usedAt: json['used_at'] == null
          ? null
          : DateTime.parse(json['used_at'] as String),
    );
  }

  /// Status as of [now]: an active code past its expiry counts as expired.
  InviteStatus statusAt(DateTime now) =>
      status == InviteStatus.active && !expiresAt.isAfter(now)
      ? InviteStatus.expired
      : status;

  InviteCode copyWith({InviteStatus? status}) => InviteCode(
    id: id,
    label: label,
    code: code,
    lastFour: lastFour,
    createdAt: createdAt,
    expiresAt: expiresAt,
    status: status ?? this.status,
    usedByName: usedByName,
    usedAt: usedAt,
  );

  @override
  List<Object?> get props => [
    id,
    label,
    code,
    lastFour,
    createdAt,
    expiresAt,
    status,
    usedByName,
    usedAt,
  ];
}
