import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_manager/core/theme/app_theme.dart';
import 'package:task_manager/features/tasks/domain/entities/task.dart';
import 'package:task_manager/features/tasks/presentation/cubit/task_cubit.dart';
import 'package:task_manager/features/tasks/presentation/cubit/task_state.dart';

/// Shows a modal bottom sheet with Status + Priority filters and Sort order.
/// All state changes are applied live as the user taps options.
Future<void> showTaskFilterSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => BlocProvider.value(
      value: context.read<TaskCubit>(),
      child: const _TaskFilterSheet(),
    ),
  );
}

class _TaskFilterSheet extends StatelessWidget {
  const _TaskFilterSheet();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return BlocBuilder<TaskCubit, TaskState>(
      builder: (context, state) {
        final cubit = context.read<TaskCubit>();
        final activeFilters = _countActiveFilters(state);
        final matchCount = state.visibleTasks.length;

        return SafeArea(
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Sheet header ──────────────────────────────────
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.tune_rounded,
                            size: 18,
                            color: cs.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Filters & Sort',
                          style: tt.titleMedium?.copyWith(
                            color: cs.onSurface,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        if (activeFilters > 0)
                          TextButton.icon(
                            onPressed: () {
                              cubit.filterByStatus(TaskStatusFilter.all);
                              cubit.filterByPriority(null);
                              cubit.sortBy(TaskSortOrder.dueDate);
                            },
                            icon: const Icon(Icons.refresh_rounded, size: 16),
                            label: const Text('Reset'),
                            style: TextButton.styleFrom(
                              foregroundColor: cs.error,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              textStyle: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // ── Status ────────────────────────────────────────
                    const _SectionLabel(label: 'Status'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        for (final f in TaskStatusFilter.values) ...[
                          Expanded(
                            child: _StatusOption(
                              filter: f,
                              selected: state.statusFilter == f,
                              onTap: () => cubit.filterByStatus(f),
                            ),
                          ),
                          if (f != TaskStatusFilter.values.last)
                            const SizedBox(width: 8),
                        ],
                      ],
                    ),

                    const SizedBox(height: 20),

                    // ── Priority ──────────────────────────────────────
                    const _SectionLabel(label: 'Priority'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _PriorityOption(
                            priority: null,
                            selected: state.priorityFilter == null,
                            onTap: () => cubit.filterByPriority(null),
                          ),
                        ),
                        const SizedBox(width: 8),
                        for (final p in TaskPriority.values) ...[
                          Expanded(
                            child: _PriorityOption(
                              priority: p,
                              selected: state.priorityFilter == p,
                              onTap: () => cubit.filterByPriority(p),
                            ),
                          ),
                          if (p != TaskPriority.values.last)
                            const SizedBox(width: 8),
                        ],
                      ],
                    ),

                    const SizedBox(height: 20),

                    // ── Sort ──────────────────────────────────────────
                    const _SectionLabel(label: 'Sort By'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        for (final order in TaskSortOrder.values) ...[
                          Expanded(
                            child: _SortOption(
                              order: order,
                              selected: state.sortOrder == order,
                              onTap: () => cubit.sortBy(order),
                            ),
                          ),
                          if (order != TaskSortOrder.values.last)
                            const SizedBox(width: 8),
                        ],
                      ],
                    ),

                    const SizedBox(height: 24),

                    // ── Apply button ──────────────────────────────────
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.check_rounded, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              'Show $matchCount task${matchCount == 1 ? '' : 's'}',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  int _countActiveFilters(TaskState state) {
    int count = 0;
    if (state.statusFilter != TaskStatusFilter.all) count++;
    if (state.priorityFilter != null) count++;
    if (state.sortOrder != TaskSortOrder.dueDate) count++;
    return count;
  }
}

// ── Section label ────────────────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Text(
      label.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: cs.onSurfaceVariant,
            letterSpacing: 1,
            fontWeight: FontWeight.w700,
          ),
    );
  }
}

// ── Status option ────────────────────────────────────────────────────────────
class _StatusOption extends StatelessWidget {
  const _StatusOption({
    required this.filter,
    required this.selected,
    required this.onTap,
  });
  final TaskStatusFilter filter;
  final bool selected;
  final VoidCallback onTap;

  IconData get _icon => switch (filter) {
        TaskStatusFilter.all => Icons.apps_rounded,
        TaskStatusFilter.pending => Icons.pending_outlined,
        TaskStatusFilter.completed => Icons.check_circle_outline_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? cs.primaryContainer
                : cs.surfaceContainerHighest.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? cs.primary : AppTheme.surfaceBorder(context),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                _icon,
                size: 20,
                color: selected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
              ),
              const SizedBox(height: 4),
              Text(
                filter.label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Priority option ──────────────────────────────────────────────────────────
class _PriorityOption extends StatelessWidget {
  const _PriorityOption({
    required this.priority,
    required this.selected,
    required this.onTap,
  });
  final TaskPriority? priority;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;

    final (Color fg, Color bg, IconData icon, String label) =
        switch (priority) {
      null => (cs.primary, cs.primaryContainer, Icons.layers_rounded, 'All'),
      TaskPriority.low => (
          AppTheme.priorityLow,
          isDark ? AppTheme.priorityLowBgDark : AppTheme.priorityLowBg,
          Icons.arrow_downward_rounded,
          'Low',
        ),
      TaskPriority.medium => (
          AppTheme.priorityMedium,
          isDark ? AppTheme.priorityMediumBgDark : AppTheme.priorityMediumBg,
          Icons.remove_rounded,
          'Medium',
        ),
      TaskPriority.high => (
          AppTheme.priorityHigh,
          isDark ? AppTheme.priorityHighBgDark : AppTheme.priorityHighBg,
          Icons.arrow_upward_rounded,
          'High',
        ),
    };

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: selected
                ? (isDark && priority != null ? fg.withValues(alpha: 0.18) : bg)
                : cs.surfaceContainerHighest.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? fg.withValues(alpha: 0.75)
                  : AppTheme.surfaceBorder(context),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, size: 18, color: selected ? fg : cs.onSurfaceVariant),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? fg : cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Sort option ──────────────────────────────────────────────────────────────
class _SortOption extends StatelessWidget {
  const _SortOption({
    required this.order,
    required this.selected,
    required this.onTap,
  });
  final TaskSortOrder order;
  final bool selected;
  final VoidCallback onTap;

  IconData get _icon => switch (order) {
        TaskSortOrder.dueDate => Icons.event_rounded,
        TaskSortOrder.priority => Icons.flag_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          decoration: BoxDecoration(
            color: selected
                ? cs.secondaryContainer
                : cs.surfaceContainerHighest.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? cs.secondary : AppTheme.surfaceBorder(context),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _icon,
                size: 18,
                color: selected ? cs.onSecondaryContainer : cs.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                order.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color:
                      selected ? cs.onSecondaryContainer : cs.onSurfaceVariant,
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.check_rounded,
                  size: 14,
                  color: cs.onSecondaryContainer,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
