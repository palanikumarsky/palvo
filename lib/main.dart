import 'package:material_ui/material_ui.dart';
import 'package:palvo/core/di/app_dependencies.dart';
import 'package:palvo/core/di/live_dependencies.dart';
import 'package:palvo/mock/mock_config.dart';
import 'package:palvo/mock/mock_dependencies.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final AppDependencies deps = MockConfig.enabled
      ? await MockDependencies.create()
      : await LiveDependencies.create();

  runApp(PalvoApp(deps: deps));
}
