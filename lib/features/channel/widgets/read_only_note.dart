import 'package:flutter/material.dart';
import 'package:palvo/core/theme/app_palette.dart';

/// Takes the composer's place where the user can't post.
class ReadOnlyNote extends StatelessWidget {
  final String text;

  const ReadOnlyNote({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: context.palette.surface,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: SafeArea(
        top: false,
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, color: context.palette.textMuted),
        ),
      ),
    );
  }
}
