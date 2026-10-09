import 'package:flutter/material.dart';

class CustomBanner extends StatelessWidget {
  final String message;
  final IconData icon;

  const CustomBanner({
    super.key,
    required this.message,
    this.icon = Icons.lock_outline,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF2FF),          // light indigo background
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start, // icon aligns with first line
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.lock_outline, size: 16, color: Color(0xFF4338CA)),
          ),
          const SizedBox(width: 10),
          Expanded(                                   // lets text wrap to 2 lines
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,                          // line spacing
                color: Color(0xFF3730A3),             // dark indigo text
              ),
            ),
          ),
        ],
      ),
    );
  }
}