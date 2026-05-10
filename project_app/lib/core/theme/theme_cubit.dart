import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._preferences) : super(ThemeMode.system);

  static const _themeModeKey = 'theme_mode';

  final SharedPreferences _preferences;

  void loadThemeMode() {
    final savedMode = _preferences.getString(_themeModeKey);
    emit(_themeModeFromStorage(savedMode));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _preferences.setString(_themeModeKey, mode.name);
    emit(mode);
  }

  Future<void> useSystemTheme() => setThemeMode(ThemeMode.system);

  Future<void> useLightTheme() => setThemeMode(ThemeMode.light);

  Future<void> useDarkTheme() => setThemeMode(ThemeMode.dark);

  Future<void> toggleTheme(bool isDark) {
    return setThemeMode(isDark ? ThemeMode.dark : ThemeMode.light);
  }

  ThemeMode _themeModeFromStorage(String? value) {
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => ThemeMode.system,
    );
  }
}
