import 'package:flutter/material.dart';
import 'package:palvo/features/home/models/direct_message.dart';

// TODO: replace with the DMs API once it exists.

List<DirectMessage> mockDirectMessages() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return [
    DirectMessage(
      id: 'd1',
      name: 'Anita Rao',
      lastMessage: 'Can you cover Friday?',
      lastMessageAt: today.add(const Duration(hours: 9, minutes: 20)),
      unreadCount: 1,
      color: const Color(0xFFB45A1F),
    ),
    DirectMessage(
      id: 'd2',
      name: 'John Mathew',
      lastMessage: 'Thanks!',
      lastMessageFromMe: true,
      lastMessageAt: today.subtract(const Duration(days: 3, hours: -14)),
      color: const Color(0xFFBE185D),
    ),
  ];
}

/// Unread messages per space id, shown in the space switcher.
const Map<String, int> mockSpaceUnreadCounts = {
  'b1c2d3e4-0000-4000-8000-000000000002': 4, // Sunrise Clinic
  'b1c2d3e4-0000-4000-8000-000000000003': 1, // Green Park Residents
};
