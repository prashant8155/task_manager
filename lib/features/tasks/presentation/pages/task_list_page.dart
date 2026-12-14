import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_manager/core/theme/app_theme.dart';
import 'package:task_manager/features/tasks/presentation/cubit/task_cubit.dart';
import 'package:task_manager/features/tasks/presentation/cubit/task_state.dart';
import 'package:task_manager/features/tasks/presentation/pages/task_details_page.dart';
import 'package:task_manager/features/tasks/presentation/pages/task_form_page.dart';
import 'package:task_manager/features/tasks/presentation/widgets/delete_confirmation_dialog.dart';
import 'package:task_manager/features/tasks/presentation/widgets/message_view.dart';
import 'package:task_manager/features/tasks/presentation/widgets/task_card.dart';
import 'package:task_manager/features/tasks/presentation/widgets/task_filter_sheet.dart';
import 'package:task_manager/features/tasks/presentation/widgets/task_list_header.dart';

class TaskListPage extends StatelessWidget {
  const TaskListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<TaskCubit, TaskState>(
        listenWhen: (prev, curr) =>
            curr.errorMessage != null && prev.errorMessage != curr.errorMessage,
        listener: (context, state) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(state.errorMessage!)),
                ],
              ),
              backgroundColor: Theme.of(context).colorScheme.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              duration: const Duration(seconds: 3),
            ),
          );
        },
        builder: (context, state) => _TaskListView(state: state),
      ),
    );
  }
}

class _TaskListView extends StatelessWidget {
  const _TaskListView({required this.state});
  final TaskState state;

  int get _activeFilterCount {
    int n = 0;
    if (state.statusFilter != TaskStatusFilter.all) n++;
    if (state.priorityFilter != null) n++;
    if (state.sortOrder != TaskSortOrder.dueDate) n++;
    return n;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final filterCount = _activeFilterCount;

    // Loading / error when list is still empty
    if (state.tasks.isEmpty) {
      switch (state.status) {
        case TaskLoadStatus.initial:
        case TaskLoadStatus.loading:
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        case TaskLoadStatus.failure:
          return Scaffold(
            body: MessageView(
              icon: Icons.cloud_off_rounded,
              message: state.errorMessage ?? 'Something went wrong.',
              action: FilledButton.icon(
                onPressed: context.read<TaskCubit>().loadTasks,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ),
          );
        case TaskLoadStatus.success:
          break;
      }
    }

    final tasks = state.visibleTasks;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [cs.primary, cs.primary.withValues(alpha: 0.78)],
                ),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: cs.primary.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(Icons.check_rounded, size: 18, color: cs.onPrimary),
            ),
            const SizedBox(width: 10),
            const Text('My Tasks'),
          ],
        ),
        actions: [
          _FilterButton(filterCount: filterCount),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(TaskFormPage.route()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Task'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: RefreshIndicator(
            onRefresh: context.read<TaskCubit>().loadTasks,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: TaskListHeader(state: state),
                ),
                if (filterCount > 0)
                  SliverToBoxAdapter(
                    child: _ActiveFilterRow(state: state),
                  ),
                if (tasks.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: MessageView(
                      icon: state.tasks.isEmpty
                          ? Icons.task_alt_rounded
                          : Icons.filter_list_off_rounded,
                      message: state.tasks.isEmpty
                          ? 'No tasks yet.\nTap "New Task" to get started.'
                          : 'No tasks match your\nsearch or filters.',
                    ),
                  )
                else ...[
                  // Section header with count & quick sort trigger
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        children: [
                          Text(
                            'Tasks',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(color: cs.onSurface),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: cs.primaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${tasks.length}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: cs.onPrimaryContainer,
                              ),
                            ),
                          ),
                          const Spacer(),
                          InkWell(
                            onTap: () => showTaskFilterSheet(context),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.cardSurface(context),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppTheme.surfaceBorder(context),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.swap_vert_rounded,
                                    size: 14,
                                    color: cs.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    state.sortOrder.label,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Task list
                  SliverPadding(
                    padding: const EdgeInsets.only(bottom: 100),
                    sliver: SliverList.builder(
                      itemCount: tasks.length,
                      itemBuilder: (context, index) {
                        final task = tasks[index];
                        return TaskCard(
                          key: ValueKey(task.id),
                          task: task,
                          onToggle: () =>
                              context.read<TaskCubit>().toggleCompletion(task),
                          onTap: () => Navigator.of(context)
                              .push(TaskDetailsPage.route(task.id)),
                          onEdit: () => Navigator.of(context)
                              .push(TaskFormPage.route(task: task)),
                          onDelete: () => confirmAndDeleteTask(context, task),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Filter button with badge ─────────────────────────────────────────────────
class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.filterCount});
  final int filterCount;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isActive = filterCount > 0;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          tooltip: 'Filters & Sort',
          icon: Icon(
            isActive ? Icons.tune_rounded : Icons.tune_outlined,
            color: isActive ? cs.primary : cs.onSurfaceVariant,
          ),
          onPressed: () => showTaskFilterSheet(context),
        ),
        if (isActive)
          Positioned(
            right: 6,
            top: 6,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: cs.primary,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '$filterCount',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: cs.onPrimary,
                  height: 1,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ── Active filter summary row ────────────────────────────────────────────────
class _ActiveFilterRow extends StatelessWidget {
  const _ActiveFilterRow({required this.state});
  final TaskState state;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final cubit = context.read<TaskCubit>();

    final chips = <Widget>[];

    if (state.statusFilter != TaskStatusFilter.all) {
      chips.add(_FilterPill(
        label: state.statusFilter.label,
        onRemove: () => cubit.filterByStatus(TaskStatusFilter.all),
      ));
    }
    if (state.priorityFilter != null) {
      chips.add(_FilterPill(
        label: state.priorityFilter!.label,
        onRemove: () => cubit.filterByPriority(null),
      ));
    }
    if (state.sortOrder != TaskSortOrder.dueDate) {
      chips.add(_FilterPill(
        label: 'Sort: ${state.sortOrder.label}',
        onRemove: () => cubit.sortBy(TaskSortOrder.dueDate),
      ));
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              children: chips,
            ),
          ),
          TextButton(
            onPressed: () {
              cubit.filterByStatus(TaskStatusFilter.all);
              cubit.filterByPriority(null);
              cubit.sortBy(TaskSortOrder.dueDate);
            },
            style: TextButton.styleFrom(
              foregroundColor: cs.error,
              textStyle:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            ),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({required this.label, required this.onRemove});
  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: cs.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: Icon(
              Icons.close_rounded,
              size: 14,
              color: cs.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
