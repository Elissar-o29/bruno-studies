import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study_planner/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:study_planner/features/settings/domain/entities/app_theme_mode.dart';

void main() {
  test('defaults to system and round-trips a saved mode', () async {
    SharedPreferences.setMockInitialValues({});
    final dataSource =
        SettingsLocalDataSourceImpl(await SharedPreferences.getInstance());

    expect(dataSource.getThemeMode(), AppThemeMode.system);

    await dataSource.saveThemeMode(AppThemeMode.dark);
    expect(dataSource.getThemeMode(), AppThemeMode.dark);
  });
}
