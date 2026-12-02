import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/layout/readable_width.dart';

/// A route for [screen], kept to a readable width in the wide layout unless
/// [fullWidth], which conversations use.
///
/// The session's repository and cubits are provided above the navigator by
/// SessionScope, so the route needs nothing handed along.
MaterialPageRoute<T> spacesRoute<T>(
  BuildContext context,
  Widget screen, {
  bool fullscreenDialog = false,
  bool fullWidth = false,
}) {
  return MaterialPageRoute<T>(
    fullscreenDialog: fullscreenDialog,
    builder: (_) => fullWidth ? screen : ReadableWidth(child: screen),
  );
}
