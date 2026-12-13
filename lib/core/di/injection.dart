import 'package:get_it/get_it.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:task_manager/core/theme/settings_local_data_source.dart';
import 'package:task_manager/core/theme/theme_cubit.dart';
import 'package:task_manager/features/tasks/data/datasources/task_local_data_source.dart';
import 'package:task_manager/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:task_manager/features/tasks/domain/repositories/task_repository.dart';
import 'package:task_manager/features/tasks/presentation/cubit/task_cubit.dart';

final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  await Hive.initFlutter();

  final tasksBox = await Hive.openBox<dynamic>('tasks');
  final settingsBox = await Hive.openBox<dynamic>('settings');

  sl
    // ── Storage ───────────────────────────────────────────────────────
    ..registerLazySingleton<TaskLocalDataSource>(
      () => HiveTaskLocalDataSource(tasksBox),
    )
    ..registerLazySingleton<SettingsLocalDataSource>(
      () => HiveSettingsLocalDataSource(settingsBox),
    )
    // ── Repositories ──────────────────────────────────────────────────
    ..registerLazySingleton<TaskRepository>(() => TaskRepositoryImpl(sl()))
    // ── Cubits ────────────────────────────────────────────────────────
    ..registerFactory(() => TaskCubit(sl()))
    ..registerFactory(() => ThemeCubit(sl()));
}
