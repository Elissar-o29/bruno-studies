import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/settings/data/datasources/settings_local_data_source.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/domain/usecases/get_theme_mode.dart';
import '../../features/settings/domain/usecases/save_theme_mode.dart';
import '../theme/theme_cubit.dart';

/// Global service locator.
final sl = GetIt.instance;

/// Registers every dependency. Call once in `main()` after Firebase is ready.
///
/// Conventions:
/// - external SDKs, data sources, repositories, use cases → lazy singletons
/// - cubits → factories (a fresh instance per screen / provider)
Future<void> initDependencies() async {
  // External
  final prefs = await SharedPreferences.getInstance();
  sl
    ..registerLazySingleton<SharedPreferences>(() => prefs)
    ..registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance)
    ..registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

  _initSettings();
}

void _initSettings() {
  sl
    // Data
    ..registerLazySingleton<SettingsLocalDataSource>(
      () => SettingsLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(sl()),
    )
    // Use cases
    ..registerLazySingleton(() => GetThemeMode(sl()))
    ..registerLazySingleton(() => SaveThemeMode(sl()))
    // Cubits
    ..registerFactory(
      () => ThemeCubit(getThemeMode: sl(), saveThemeMode: sl()),
    );
}
