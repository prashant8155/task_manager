import 'package:task_manager/features/tasks/domain/entities/task.dart';

/// Converts between the [Task] entity and its stored map form.
abstract final class TaskModel {
  static Map<String, dynamic> toMap(Task task) => {
        'id': task.id,
        'title': task.title,
        'description': task.description,
        'priority': task.priority.name,
        'dueDate': task.dueDate.toIso8601String(),
        'isCompleted': task.isCompleted,
      };

  static Task fromMap(Map<dynamic, dynamic> map) => Task(
        id: map['id'] as String,
        title: map['title'] as String,
        description: map['description'] as String? ?? '',
        priority: TaskPriority.values.byName(map['priority'] as String),
        dueDate: DateTime.parse(map['dueDate'] as String),
        isCompleted: map['isCompleted'] as bool? ?? false,
      );
}
