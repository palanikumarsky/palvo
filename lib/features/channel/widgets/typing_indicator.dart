import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/theme/app_palette.dart';

/// "Meena is typing…" with three pulsing dots. Empty when no one is typing.
class TypingIndicator extends StatefulWidget {
  final List<String> names;

  const TypingIndicator({super.key, required this.names});

  static String label(List<String> names) => switch (names) {
    [] => '',
    [final one] => '$one is typing…',
    [final a, final b] => '$a and $b are typing…',
    _ => 'Several people are typing…',
  };

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void initState() {
    super.initState();
    if (widget.names.isNotEmpty) _controller.repeat();
  }

  @override
  void didUpdateWidget(TypingIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.names.isEmpty) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.names.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(68, 2, 16, 8),
      child: Row(
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => Row(
              children: [
                for (var i = 0; i < 3; i++)
                  Container(
                    width: 7,
                    height: 7,
                    margin: const EdgeInsets.only(right: 3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      // Each dot lights up in turn.
                      color: ((_controller.value * 3).floor() == i)
                          ? context.palette.textMuted
                          : context.palette.divider,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              TypingIndicator.label(widget.names),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 14, color: context.palette.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}
