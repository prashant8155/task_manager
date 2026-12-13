import 'package:task_manager/core/error/storage_exception.dart';
import 'package:task_manager/features/tasks/data/datasources/task_local_data_source.dart';
import 'package:task_manager/features/tasks/data/models/task_model.dart';
import 'package:task_manager/features/tasks/domain/entities/task.dart';
import 'package:task_manager/features/tasks/domain/repositories/task_repository.dart';

class TaskRepositoryImpl implements TaskRepository {
  const TaskRepositoryImpl(this._dataSource);

  final TaskLocalDataSource _dataSource;

  @override
  Future<List<Task>> getTasks() => _guard(
        'Could not load tasks.',
        () async => _dataSource.readAll().map(TaskModel.fromMap).toList(),
      );

  @override
  Future<void> addTask(Task task) => _guard(
        'Could not add the task.',
        () => _dataSource.write(task.id, TaskModel.toMap(task)),
      );

  @override
  Future<void> updateTask(Task task) => _guard(
        'Could not update the task.',
        () => _dataSource.write(task.id, TaskModel.toMap(task)),
      );

  @override
  Future<void> deleteTask(String id) => _guard(
        'Could not delete the task.',
        () => _dataSource.delete(id),
      );

  Future<T> _guard<T>(String message, Future<T> Function() action) async {
    try {
      return await action();
    } catch (_) {
      throw StorageException(message);
    }
  }
}
