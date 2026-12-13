import 'package:equatable/equatable.dart';
import 'package:task_manager/features/tasks/domain/entities/task.dart';

enum TaskLoadStatus { initial, loading, success, failure }

enum TaskStatusFilter {
  all('All'),
  pending('Pending'),
  completed('Completed');

  const TaskStatusFilter(this.label);

  final String label;
}

enum TaskSortOrder {
  dueDate('Due date'),
  priority('Priority');

  const TaskSortOrder(this.label);

  final String label;
}

class TaskState extends Equatable {
  const TaskState({
    this.status = TaskLoadStatus.initial,
    this.tasks = const [],
    this.searchQuery = '',
    this.statusFilter = TaskStatusFilter.all,
    this.priorityFilter,
    this.sortOrder = TaskSortOrder.dueDate,
    this.errorMessage,
  });

  final TaskLoadStatus status;

  /// Every stored task. The UI renders [visibleTasks].
  final List<Task> tasks;
  final String searchQuery;
  final TaskStatusFilter statusFilter;

  /// `null` means all priorities.
  final TaskPriority? priorityFilter;
  final TaskSortOrder sortOrder;
  final String? errorMessage;

  /// Derived on demand, so it can never drift out of sync with [tasks].
  List<Task> get visibleTasks {
    final query = searchQuery.trim().toLowerCase();

    final result = tasks.where((task) {
      final matchesQuery = task.title.toLowerCase().contains(query);
      final matchesStatus = switch (statusFilter) {
        TaskStatusFilter.all => true,
        TaskStatusFilter.pending => !task.isCompleted,
        TaskStatusFilter.completed => task.isCompleted,
      };
      final matchesPriority =
          priorityFilter == null || task.priority == priorityFilter;
      return matchesQuery && matchesStatus && matchesPriority;
    }).toList();

    result.sort((a, b) {
      final byDate = a.dueDate.compareTo(b.dueDate);
      final byPriority = b.priority.index.compareTo(a.priority.index);
      return switch (sortOrder) {
        TaskSortOrder.dueDate => byDate != 0 ? byDate : byPriority,
        TaskSortOrder.priority => byPriority != 0 ? byPriority : byDate,
      };
    });
    return result;
  }

  int get totalCount => tasks.length;
  int get completedCount => tasks.where((task) => task.isCompleted).length;
  int get pendingCount => totalCount - completedCount;

  /// [errorMessage] is intentionally not carried over: an error is one-off.
  /// [priorityFilter] is a function so that it can be reset to `null`.
  TaskState copyWith({
    TaskLoadStatus? status,
    List<Task>? tasks,
    String? searchQuery,
    TaskStatusFilter? statusFilter,
    TaskPriority? Function()? priorityFilter,
    TaskSortOrder? sortOrder,
    String? errorMessage,
  }) {
    return TaskState(
      status: status ?? this.status,
      tasks: tasks ?? this.tasks,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter: statusFilter ?? this.statusFilter,
      priorityFilter:
          priorityFilter == null ? this.priorityFilter : priorityFilter(),
      sortOrder: sortOrder ?? this.sortOrder,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        tasks,
        searchQuery,
        statusFilter,
        priorityFilter,
        sortOrder,
        errorMessage,
      ];
}
