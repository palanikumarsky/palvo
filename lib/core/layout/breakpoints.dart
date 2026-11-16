import 'package:flutter/widgets.dart';

/// Layout breakpoints, matching palvo-web.
class Breakpoints {
  /// From this width up the app shows the sidebar layout instead of the
  /// bottom navigation (Tailwind's `lg`, where palvo-web shows its sidebar).
  static const double wide = 1024;

  /// Thread panel width as a share of the chat plus the panel, with pixel
  /// limits (palvo-web's THREAD_PANEL).
  static const double threadRatio = 0.28;
  static const double threadMinWidth = 320;
  static const double threadMaxWidth = 720;
}

extension LayoutContext on BuildContext {
  /// Whether the window is wide enough for the sidebar layout.
  bool get isWideLayout => MediaQuery.sizeOf(this).width >= Breakpoints.wide;
}
