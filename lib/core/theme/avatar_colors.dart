import 'package:material_ui/material_ui.dart';

const _avatarColors = [
  Color(0xFF4F46E5), // indigo
  Color(0xFF2D679D), // blue
  Color(0xFFB45A1F), // amber brown
  Color(0xFF0F766E), // teal
  Color(0xFFBE185D), // pink
  Color(0xFF7C3AED), // violet
  Color(0xFF2F7A57), // green
  Color(0xFF64748B), // slate
];

/// The API has no avatar colors, so derive a stable one from an id.
Color avatarColorFor(String id) =>
    _avatarColors[id.codeUnits.fold(0, (a, b) => a + b) % _avatarColors.length];

String initialOf(String name) =>
    name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
