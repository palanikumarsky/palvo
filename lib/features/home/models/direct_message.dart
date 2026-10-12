import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// A one-to-one conversation with its latest message preview.
class DirectMessage extends Equatable {
  final String id;
  final String name;
  final String lastMessage;
  final bool lastMessageFromMe;
  final DateTime lastMessageAt;
  final int unreadCount;
  final Color color;

  const DirectMessage({
    required this.id,
    required this.name,
    required this.lastMessage,
    this.lastMessageFromMe = false,
    required this.lastMessageAt,
    this.unreadCount = 0,
    required this.color,
  });

  String get initial =>
      name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();

  @override
  List<Object?> get props => [
    id,
    name,
    lastMessage,
    lastMessageFromMe,
    lastMessageAt,
    unreadCount,
    color,
  ];
}
