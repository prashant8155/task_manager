import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_manager/core/error/storage_exception.dart';
import 'package:task_manager/features/tasks/domain/entities/task.dart';
import 'package:task_manager/features/tasks/presentation/cubit/task_cubit.dart';
import 'package:task_manager/features/tasks/presentation/cubit/task_state.dart';

import '../../../helpers/test_helpers.dart';

void main() {
  late MockTaskRepository repository;

  setUpAll(() => registerFallbackValue(milkTask));

  setUp(() => repository = MockTaskRepository());

  TaskCubit buildCubit() => TaskCubit(repository, idGenerator: () => 'new-id');

  void stubTasks(List<Task> tasks) =>
      when(() => repository.getTasks()).thenAnswer((_) async => tasks);

  TaskState loaded(List<Task> tasks) =>
      TaskState(status: TaskLoadStatus.success, tasks: tasks);

  test('initial state', () {
    expect(buildCubit().state, const TaskState());
  });

  group('loadTasks', () {
    blocTest<TaskCubit, TaskState>(
      'emits loading then success',
      setUp: () => stubTasks([milkTask]),
      build: buildCubit,
      act: (cubit) => cubit.loadTasks(),
      expect: () => [
        const TaskState(status: TaskLoadStatus.loading),
        loaded([milkTask]),
      ],
    );

    blocTest<TaskCubit, TaskState>(
      'emits loading then failure when storage throws',
      setUp: () => when(() => repository.getTasks())
          .thenThrow(const StorageException('Could not load tasks.')),
      build: buildCubit,
      act: (cubit) => cubit.loadTasks(),
      expect: () => const [
        TaskState(status: TaskLoadStatus.loading),
        TaskState(
          status: TaskLoadStatus.failure,
          errorMessage: 'Could not load tasks.',
        ),
      ],
    );
  });

  group('mutations', () {
    final added = Task(
      id: 'new-id',
      title: 'Call mom',
      dueDate: DateTime(2030),
    );

    blocTest<TaskCubit, TaskState>(
      'addTask trims input, saves and reloads',
      setUp: () {
        when(() => repository.addTask(any())).thenAnswer((_) async {});
        stubTasks([added]);
      },
      build: buildCubit,
      act: (cubit) =>
          cubit.addTask(title: '  Call mom ', dueDate: DateTime(2030)),
      expect: () => [
        loaded([added]),
      ],
      verify: (_) => verify(() => repository.addTask(added)).called(1),
    );

    final updated = milkTask.copyWith(title: 'Buy oat milk');

    blocTest<TaskCubit, TaskState>(
      'updateTask saves and reloads',
      setUp: () {
        when(() => repository.updateTask(any())).thenAnswer((_) async {});
        stubTasks([updated]);
      },
      build: buildCubit,
      seed: () => loaded([milkTask]),
      act: (cubit) => cubit.updateTask(updated),
      expect: () => [
        loaded([updated]),
      ],
      verify: (_) => verify(() => repository.updateTask(updated)).called(1),
    );

    blocTest<TaskCubit, TaskState>(
      'deleteTask removes the task',
      setUp: () {
        when(() => repository.deleteTask(any())).thenAnswer((_) async {});
        stubTasks([]);
      },
      build: buildCubit,
      seed: () => loaded([milkTask]),
      act: (cubit) => cubit.deleteTask(milkTask.id),
      expect: () => [loaded([])],
      verify: (_) => verify(() => repository.deleteTask(milkTask.id)).called(1),
    );

    final completed = milkTask.copyWith(isCompleted: true);

    blocTest<TaskCubit, TaskState>(
      'toggleCompletion marks a pending task as completed',
      setUp: () {
        when(() => repository.updateTask(any())).thenAnswer((_) async {});
        stubTasks([completed]);
      },
      build: buildCubit,
      seed: () => loaded([milkTask]),
      act: (cubit) => cubit.toggleCompletion(milkTask),
      expect: () => [
        loaded([completed]),
      ],
      verify: (_) => verify(() => repository.updateTask(completed)).called(1),
    );

    blocTest<TaskCubit, TaskState>(
      'keeps the list and reports an error when a write fails',
      setUp: () => when(() => repository.deleteTask(any()))
          .thenThrow(const StorageException('Could not delete the task.')),
      build: buildCubit,
      seed: () => loaded([milkTask]),
      act: (cubit) => cubit.deleteTask(milkTask.id),
      expect: () => [
        loaded([milkTask]).copyWith(errorMessage: 'Could not delete the task.'),
      ],
    );
  });

  group('search, filter and sort', () {
    final seed = loaded([milkTask, reportTask]);

    blocTest<TaskCubit, TaskState>(
      'filters by status',
      build: buildCubit,
      seed: () => seed,
      act: (cubit) => cubit.filterByStatus(TaskStatusFilter.completed),
      verify: (cubit) => expect(cubit.state.visibleTasks, [reportTask]),
    );

    blocTest<TaskCubit, TaskState>(
      'filters by priority and can reset to all',
      build: buildCubit,
      seed: () => seed,
      act: (cubit) => cubit
        ..filterByPriority(TaskPriority.high)
        ..filterByPriority(null),
      expect: () => [
        seed.copyWith(priorityFilter: () => TaskPriority.high),
        seed,
      ],
    );

    blocTest<TaskCubit, TaskState>(
      'searches by title, ignoring case',
      build: buildCubit,
      seed: () => seed,
      act: (cubit) => cubit.search('MILK'),
      verify: (cubit) => expect(cubit.state.visibleTasks, [milkTask]),
    );

    blocTest<TaskCubit, TaskState>(
      'applies search and filters together',
      build: buildCubit,
      seed: () => seed,
      act: (cubit) => cubit
        ..search('milk')
        ..filterByStatus(TaskStatusFilter.completed),
      verify: (cubit) => expect(cubit.state.visibleTasks, isEmpty),
    );

    blocTest<TaskCubit, TaskState>(
      'sorts by priority, highest first',
      build: buildCubit,
      seed: () => loaded([reportTask, milkTask]),
      act: (cubit) => cubit.sortBy(TaskSortOrder.priority),
      verify: (cubit) =>
          expect(cubit.state.visibleTasks, [milkTask, reportTask]),
    );
  });
}
