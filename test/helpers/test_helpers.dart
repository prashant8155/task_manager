import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_manager/core/theme/settings_local_data_source.dart';
import 'package:task_manager/core/theme/theme_cubit.dart';
import 'package:task_manager/features/tasks/domain/entities/task.dart';
import 'package:task_manager/features/tasks/domain/repositories/task_repository.dart';
import 'package:task_manager/features/tasks/presentation/cubit/task_cubit.dart';
import 'package:task_manager/features/tasks/presentation/cubit/task_state.dart';

class MockTaskRepository extends Mock implements TaskRepository {}

class MockTaskCubit extends MockCubit<TaskState> implements TaskCubit {}

class MockThemeCubit extends MockCubit<ThemeMode> implements ThemeCubit {}

class MockSettingsLocalDataSource extends Mock
    implements SettingsLocalDataSource {}

final milkTask = Task(
  id: '1',
  title: 'Buy milk',
  description: 'Two litres',
  priority: TaskPriority.high,
  dueDate: DateTime(2030, 1, 15),
);

final reportTask = Task(
  id: '2',
  title: 'Write report',
  priority: TaskPriority.low,
  dueDate: DateTime(2030, 2, 1),
  isCompleted: true,
);

extension PumpWithCubit on WidgetTester {
  Future<void> pumpWithCubit(TaskCubit cubit, Widget page) => pumpWidget(
        BlocProvider<TaskCubit>.value(
          value: cubit,
          child: MaterialApp(home: page),
        ),
      );
}
