import 'package:material_ui/material_ui.dart';

/// Rounded square with a centred icon on a tinted background, e.g. the
/// moon next to "Theme" or the amber clock on "Request sent".
class IconTile extends StatelessWidget {
  final IconData icon;
  final Color background;
  final Color foreground;
  final double size;

  const IconTile({
    super.key,
    required this.icon,
    required this.background,
    required this.foreground,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Icon(icon, size: size * 0.46, color: foreground),
    );
  }
}
