import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/check_email_verified.dart';
import '../../features/auth/domain/usecases/get_current_user.dart';
import '../../features/auth/domain/usecases/login.dart';
import '../../features/auth/domain/usecases/logout.dart';
import '../../features/auth/domain/usecases/register.dart';
import '../../features/auth/domain/usecases/send_email_verification.dart';
import '../../features/auth/domain/usecases/watch_auth_state.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/login_cubit.dart';
import '../../features/auth/presentation/cubit/register_cubit.dart';
import '../../features/auth/presentation/cubit/verify_email_cubit.dart';
import '../../features/settings/data/datasources/settings_local_data_source.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/domain/usecases/get_theme_mode.dart';
import '../../features/settings/domain/usecases/save_theme_mode.dart';
import '../../features/subjects/data/datasources/subjects_remote_data_source.dart';
import '../../features/subjects/data/repositories/subjects_repository_impl.dart';
import '../../features/subjects/domain/repositories/subjects_repository.dart';
import '../../features/subjects/domain/usecases/add_subject.dart';
import '../../features/subjects/domain/usecases/delete_subject.dart';
import '../../features/subjects/domain/usecases/watch_subjects.dart';
import '../../features/tasks/data/datasources/tasks_remote_data_source.dart';
import '../../features/tasks/data/repositories/tasks_repository_impl.dart';
import '../../features/tasks/domain/repositories/tasks_repository.dart';
import '../../features/tasks/domain/usecases/add_task.dart';
import '../../features/tasks/domain/usecases/delete_task.dart';
import '../../features/tasks/domain/usecases/update_task_progress.dart';
import '../../features/tasks/domain/usecases/watch_tasks.dart';
import '../services/user_scope.dart';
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
    ..registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance)
    ..registerLazySingleton<UserScope>(() => UserScope(sl(), sl()));

  _initSettings();
  _initAuth();
  _initTasks();
  _initSubjects();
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

void _initAuth() {
  sl
    // Data
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(sl(), sl()),
    )
    ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()))
    // Use cases
    ..registerLazySingleton(() => WatchAuthState(sl()))
    ..registerLazySingleton(() => GetCurrentUser(sl()))
    ..registerLazySingleton(() => Register(sl()))
    ..registerLazySingleton(() => Login(sl()))
    ..registerLazySingleton(() => Logout(sl()))
    ..registerLazySingleton(() => SendEmailVerification(sl()))
    ..registerLazySingleton(() => CheckEmailVerified(sl()))
    // Cubits
    ..registerFactory(
      () => AuthCubit(watchAuthState: sl(), getCurrentUser: sl(), logout: sl()),
    )
    ..registerFactory(() => LoginCubit(sl()))
    ..registerFactory(() => RegisterCubit(sl()))
    ..registerFactory(
      () => VerifyEmailCubit(
        checkEmailVerified: sl(),
        sendEmailVerification: sl(),
      ),
    );
}

void _initTasks() {
  sl
    // Data
    ..registerLazySingleton<TasksRemoteDataSource>(
      () => TasksRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<TasksRepository>(() => TasksRepositoryImpl(sl()))
    // Use cases
    ..registerLazySingleton(() => WatchTasks(sl()))
    ..registerLazySingleton(() => AddTask(sl()))
    ..registerLazySingleton(() => UpdateTaskProgress(sl()))
    ..registerLazySingleton(() => DeleteTask(sl()));
}

void _initSubjects() {
  sl
    // Data
    ..registerLazySingleton<SubjectsRemoteDataSource>(
      () => SubjectsRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<SubjectsRepository>(
      () => SubjectsRepositoryImpl(sl(), sl()),
    )
    // Use cases
    ..registerLazySingleton(() => WatchSubjects(sl()))
    ..registerLazySingleton(() => AddSubject(sl()))
    ..registerLazySingleton(() => DeleteSubject(sl()));
}
