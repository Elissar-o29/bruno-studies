import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/app_theme_mode.dart';

abstract interface class SettingsLocalDataSource {
  AppThemeMode getThemeMode();

  Future<void> saveThemeMode(AppThemeMode mode);
}

class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  const SettingsLocalDataSourceImpl(this._prefs);

  final SharedPreferences _prefs;

  @override
  AppThemeMode getThemeMode() {
    final stored = _prefs.getString(AppConstants.themeModeKey);
    return AppThemeMode.values.asNameMap()[stored] ?? AppThemeMode.system;
  }

  @override
  Future<void> saveThemeMode(AppThemeMode mode) async {
    final ok = await _prefs.setString(AppConstants.themeModeKey, mode.name);
    if (!ok) throw const CacheException('Could not save theme mode');
  }
}
