import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App-wide System / Light / Dark preference, saved across launches.
class ThemeCubit extends Cubit<ThemeMode> {
  static const _key = 'theme_mode';

  final SharedPreferences? _prefs;

  /// Starts from the saved choice in [prefs]. Without [prefs] (tests) the
  /// choice starts at System and lasts only until the app closes.
  ThemeCubit({SharedPreferences? prefs}) : _prefs = prefs, super(_saved(prefs));

  static ThemeMode _saved(SharedPreferences? prefs) =>
      ThemeMode.values.asNameMap()[prefs?.getString(_key)] ?? ThemeMode.system;

  void setMode(ThemeMode mode) {
    emit(mode);
    if (_prefs case final prefs?) unawaited(prefs.setString(_key, mode.name));
  }
}
