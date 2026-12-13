import 'package:task_manager/features/tasks/domain/entities/task.dart';

/// Every method throws a `StorageException` when storage fails.
abstract interface class TaskRepository {
  Future<List<Task>> getTasks();
  Future<void> addTask(Task task);
  Future<void> updateTask(Task task);
  Future<void> deleteTask(String id);
}
