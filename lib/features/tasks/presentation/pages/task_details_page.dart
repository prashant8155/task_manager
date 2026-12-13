import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:task_manager/core/theme/app_theme.dart';
import 'package:task_manager/features/tasks/domain/entities/task.dart';
import 'package:task_manager/features/tasks/presentation/cubit/task_cubit.dart';
import 'package:task_manager/features/tasks/presentation/pages/task_form_page.dart';
import 'package:task_manager/features/tasks/presentation/widgets/delete_confirmation_dialog.dart';
import 'package:task_manager/features/tasks/presentation/widgets/priority_badge.dart';

class TaskDetailsPage extends StatelessWidget {
  const TaskDetailsPage({required this.taskId, super.key});

  final String taskId;

  static Route<void> route(String taskId) =>
      MaterialPageRoute(builder: (_) => TaskDetailsPage(taskId: taskId));

  @override
  Widget build(BuildContext context) {
    final Task? task = context.select(
      (TaskCubit c) => c.state.tasks.where((t) => t.id == taskId).firstOrNull,
    );

    if (task == null) {
      return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
    }

    final cs = Theme.of(context).colorScheme;
    final isOverdue = task.isOverdue(DateTime.now());

    final priorityColor = switch (task.priority) {
      TaskPriority.low => AppTheme.priorityLow,
      TaskPriority.medium => AppTheme.priorityMedium,
      TaskPriority.high => AppTheme.priorityHigh,
    };

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Sliver hero header ───────────────────────────────────────
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: cs.surface,
            surfaceTintColor: Colors.transparent,
            leading: _BackButton(),
            actions: [
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () =>
                    Navigator.of(context).push(TaskFormPage.route(task: task)),
              ),
              IconButton(
                tooltip: 'Delete',
                icon: Icon(Icons.delete_outline_rounded, color: cs.error),
                onPressed: () async {
                  final nav = Navigator.of(context);
                  if (await confirmAndDeleteTask(context, task)) nav.pop();
                },
              ),
              const SizedBox(width: 4),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: _HeroHeader(
                task: task,
                priorityColor: priorityColor,
                isOverdue: isOverdue,
              ),
            ),
          ),

          // ── Body sections ────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Description
                _SectionCard(
                  icon: Icons.notes_rounded,
                  title: 'Description',
                  child: Text(
                    task.description.isEmpty
                        ? 'No description provided.'
                        : task.description,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: task.description.isEmpty
                              ? cs.onSurfaceVariant.withValues(alpha: 0.6)
                              : cs.onSurface,
                          fontStyle: task.description.isEmpty
                              ? FontStyle.italic
                              : FontStyle.normal,
                          height: 1.65,
                        ),
                  ),
                ),

                const SizedBox(height: 12),

                // Details grid
                _SectionCard(
                  icon: Icons.info_outline_rounded,
                  title: 'Details',
                  child: Column(
                    children: [
                      _DetailRow(
                        icon: Icons.event_rounded,
                        label: 'Due date',
                        value: DateFormat.yMMMMd().format(task.dueDate),
                        valueColor: isOverdue ? cs.error : null,
                        trailing: isOverdue
                            ? _Chip(
                                label: 'Overdue',
                                fg: cs.onErrorContainer,
                                bg: cs.errorContainer,
                              )
                            : null,
                      ),
                      const Divider(height: 20),
                      _DetailRow(
                        icon: Icons.flag_rounded,
                        label: 'Priority',
                        value: task.priority.label,
                        valueColor: priorityColor,
                        trailing: PriorityBadge(priority: task.priority),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Completion toggle
                _SectionCard(
                  icon: Icons.check_circle_outline_rounded,
                  title: 'Status',
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              task.isCompleted
                                  ? 'Completed'
                                  : 'Mark as complete',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: task.isCompleted
                                        ? AppTheme.priorityLow
                                        : cs.onSurface,
                                  ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              task.isCompleted
                                  ? 'Task is done. Tap to mark pending.'
                                  : 'Toggle when you finish this task.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: cs.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: task.isCompleted,
                        onChanged: (_) =>
                            context.read<TaskCubit>().toggleCompletion(task),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Edit button
                OutlinedButton.icon(
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit Task'),
                  onPressed: () => Navigator.of(context)
                      .push(TaskFormPage.route(task: task)),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Back button with frosted circular bg ─────────────────────────────────────
class _BackButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Material(
        color: cs.surface.withValues(alpha: 0.85),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => Navigator.of(context).pop(),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child:
                Icon(Icons.arrow_back_rounded, size: 20, color: cs.onSurface),
          ),
        ),
      ),
    );
  }
}

// ── Hero gradient header (expanded state) ────────────────────────────────────
class _HeroHeader extends StatelessWidget {
  const _HeroHeader({
    required this.task,
    required this.priorityColor,
    required this.isOverdue,
  });

  final Task task;
  final Color priorityColor;
  final bool isOverdue;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            priorityColor.withValues(alpha: isDark ? 0.25 : 0.14),
            priorityColor.withValues(alpha: isDark ? 0.08 : 0.04),
          ],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 72, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Badges row
          Row(
            children: [
              PriorityBadge(priority: task.priority),
              const SizedBox(width: 8),
              _Chip(
                label: task.isCompleted ? 'Completed' : 'Pending',
                fg: task.isCompleted
                    ? AppTheme.priorityLow
                    : cs.onSecondaryContainer,
                bg: task.isCompleted
                    ? AppTheme.priorityLow.withValues(alpha: 0.12)
                    : cs.secondaryContainer,
                icon: task.isCompleted
                    ? Icons.check_circle_rounded
                    : Icons.pending_rounded,
              ),
              if (isOverdue) ...[
                const SizedBox(width: 8),
                _Chip(
                  label: 'Overdue',
                  fg: cs.onErrorContainer,
                  bg: cs.errorContainer,
                  icon: Icons.warning_amber_rounded,
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          // Title
          Text(
            task.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: tt.headlineSmall?.copyWith(
              color: task.isCompleted ? cs.onSurfaceVariant : cs.onSurface,
              decoration: task.isCompleted ? TextDecoration.lineThrough : null,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 8),
          // Due date
          Row(
            children: [
              Icon(
                Icons.event_rounded,
                size: 14,
                color: isOverdue ? cs.error : cs.onSurfaceVariant,
              ),
              const SizedBox(width: 5),
              Text(
                'Due ${DateFormat.yMMMMd().format(task.dueDate)}',
                style: tt.bodySmall?.copyWith(
                  color: isOverdue ? cs.error : cs.onSurfaceVariant,
                  fontWeight: isOverdue ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Shared chip ──────────────────────────────────────────────────────────────
class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.fg,
    required this.bg,
    this.icon,
  });
  final String label;
  final Color fg;
  final Color bg;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(label,
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w700, color: fg)),
        ],
      ),
    );
  }
}

// ── Section card ─────────────────────────────────────────────────────────────
class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
  });
  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: cs.outlineVariant.withValues(alpha: 0.5), width: 1),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 14, color: cs.onPrimaryContainer),
              ),
              const SizedBox(width: 8),
              Text(title,
                  style: tt.labelMedium
                      ?.copyWith(color: cs.onSurface, letterSpacing: 0.1)),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

// ── Detail row ───────────────────────────────────────────────────────────────
class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.trailing,
  });
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Row(
      children: [
        Icon(icon, size: 16, color: cs.onSurfaceVariant),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
            Text(value,
                style: tt.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? cs.onSurface)),
          ],
        ),
        const Spacer(),
        if (trailing != null) trailing!,
      ],
    );
  }
}
