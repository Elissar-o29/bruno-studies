import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/settings/domain/entities/app_theme_mode.dart';
import '../../features/settings/domain/usecases/get_theme_mode.dart';
import '../../features/settings/domain/usecases/save_theme_mode.dart';
import '../usecase/usecase.dart';

/// Holds the current [ThemeMode] and persists changes via the settings use cases.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({
    required this._getThemeMode,
    required this._saveThemeMode,
  }) : super(ThemeMode.system);

  final GetThemeMode _getThemeMode;
  final SaveThemeMode _saveThemeMode;

  Future<void> load() async {
    final result = await _getThemeMode(const NoParams());
    result.match((_) {}, (mode) => emit(_toThemeMode(mode)));
  }

  Future<void> setMode(ThemeMode mode) async {
    emit(mode);
    await _saveThemeMode(_toAppThemeMode(mode));
  }

  static ThemeMode _toThemeMode(AppThemeMode mode) => switch (mode) {
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
        AppThemeMode.system => ThemeMode.system,
      };

  static AppThemeMode _toAppThemeMode(ThemeMode mode) => switch (mode) {
        ThemeMode.light => AppThemeMode.light,
        ThemeMode.dark => AppThemeMode.dark,
        ThemeMode.system => AppThemeMode.system,
      };
}
