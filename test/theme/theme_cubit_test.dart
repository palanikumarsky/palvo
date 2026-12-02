@Tags(['bloc'])
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:palvo/core/theme/theme_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('starts at System when nothing is saved', () async {
    final prefs = await SharedPreferences.getInstance();
    expect(ThemeCubit(prefs: prefs).state, ThemeMode.system);
  });

  test('the chosen mode is there on the next launch', () async {
    final prefs = await SharedPreferences.getInstance();
    ThemeCubit(prefs: prefs).setMode(ThemeMode.light);

    expect(ThemeCubit(prefs: prefs).state, ThemeMode.light);
  });

  test('an unknown saved value falls back to System', () async {
    SharedPreferences.setMockInitialValues({'theme_mode': 'sepia'});
    final prefs = await SharedPreferences.getInstance();
    expect(ThemeCubit(prefs: prefs).state, ThemeMode.system);
  });
}
