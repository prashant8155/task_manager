import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_manager/core/error/storage_exception.dart';
import 'package:task_manager/features/tasks/domain/entities/task.dart';
import 'package:task_manager/features/tasks/domain/repositories/task_repository.dart';
import 'package:task_manager/features/tasks/presentation/cubit/task_state.dart';

class TaskCubit extends Cubit<TaskState> {
  TaskCubit(this._repository, {String Function()? idGenerator})
      : _generateId = idGenerator ?? _timestampId,
        super(const TaskState());

  final TaskRepository _repository;
  final String Function() _generateId;

  static String _timestampId() =>
      DateTime.now().microsecondsSinceEpoch.toString();

  Future<void> loadTasks() async {
    emit(state.copyWith(status: TaskLoadStatus.loading));
    try {
      final tasks = await _repository.getTasks();
      emit(state.copyWith(status: TaskLoadStatus.success, tasks: tasks));
    } on StorageException catch (e) {
      emit(
        state.copyWith(
          status: TaskLoadStatus.failure,
          errorMessage: e.message,
        ),
      );
    }
  }

  Future<bool> addTask({
    required String title,
    required DateTime dueDate,
    String description = '',
    TaskPriority priority = TaskPriority.medium,
  }) {
    final task = Task(
      id: _generateId(),
      title: title.trim(),
      description: description.trim(),
      priority: priority,
      dueDate: dueDate,
    );
    return _mutate(() => _repository.addTask(task));
  }

  Future<bool> updateTask(Task task) {
    final cleaned = task.copyWith(
      title: task.title.trim(),
      description: task.description.trim(),
    );
    return _mutate(() => _repository.updateTask(cleaned));
  }

  Future<bool> toggleCompletion(Task task) {
    return _mutate(
      () => _repository.updateTask(
        task.copyWith(isCompleted: !task.isCompleted),
      ),
    );
  }

  Future<bool> deleteTask(String id) =>
      _mutate(() => _repository.deleteTask(id));

  void search(String query) => emit(state.copyWith(searchQuery: query));

  void filterByStatus(TaskStatusFilter filter) =>
      emit(state.copyWith(statusFilter: filter));

  void filterByPriority(TaskPriority? priority) =>
      emit(state.copyWith(priorityFilter: () => priority));

  void sortBy(TaskSortOrder order) => emit(state.copyWith(sortOrder: order));

  /// Runs a write, then reloads so that storage stays the source of truth.
  /// Returns whether it succeeded.
  Future<bool> _mutate(Future<void> Function() write) async {
    // Clear an old error first, so the same message can be reported again.
    if (state.errorMessage != null) emit(state.copyWith());
    try {
      await write();
      final tasks = await _repository.getTasks();
      emit(state.copyWith(status: TaskLoadStatus.success, tasks: tasks));
      return true;
    } on StorageException catch (e) {
      emit(state.copyWith(errorMessage: e.message));
      return false;
    }
  }
}
