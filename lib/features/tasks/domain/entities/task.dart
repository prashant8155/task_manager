import 'package:equatable/equatable.dart';

enum TaskPriority {
  low('Low'),
  medium('Medium'),
  high('High');

  const TaskPriority(this.label);

  final String label;
}

class Task extends Equatable {
  const Task({
    required this.id,
    required this.title,
    required this.dueDate,
    this.description = '',
    this.priority = TaskPriority.medium,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String description;
  final TaskPriority priority;
  final DateTime dueDate;
  final bool isCompleted;

  /// A task is overdue only after its due day has fully passed.
  bool isOverdue(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return !isCompleted && dueDate.isBefore(today);
  }

  Task copyWith({
    String? title,
    String? description,
    TaskPriority? priority,
    DateTime? dueDate,
    bool? isCompleted,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object?> get props =>
      [id, title, description, priority, dueDate, isCompleted];
}
