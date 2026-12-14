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
    final now = DateTime.now();
    final isOverdue = task.isOverdue(now);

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
            expandedHeight: 215,
            pinned: true,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  child: Column(
                    children: [
                      // Description
                      _SectionCard(
                        icon: Icons.notes_rounded,
                        title: 'Description',
                        child: Text(
                          task.description.isEmpty
                              ? 'No description provided.'
                              : task.description,
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: task.description.isEmpty
                                        ? cs.onSurfaceVariant
                                            .withValues(alpha: 0.65)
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
                              subtitle: _relativeDueLabel(task.dueDate, now),
                              valueColor: isOverdue ? cs.error : null,
                              trailing: isOverdue
                                  ? _Chip(
                                      label: 'Overdue',
                                      fg: cs.onErrorContainer,
                                      bg: cs.errorContainer,
                                    )
                                  : null,
                            ),
                            const Divider(height: 22),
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
                                        : 'In progress',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: task.isCompleted
                                              ? AppTheme.priorityLow
                                              : cs.onSurface,
                                        ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    task.isCompleted
                                        ? 'Task is done. Toggle to reopen.'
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
                              onChanged: (_) => context
                                  .read<TaskCubit>()
                                  .toggleCompletion(task),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardSurface(context),
          border: Border(
            top: BorderSide(color: AppTheme.surfaceBorder(context)),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Edit Task'),
                        onPressed: () => Navigator.of(context)
                            .push(TaskFormPage.route(task: task)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        icon: Icon(
                          task.isCompleted
                              ? Icons.replay_rounded
                              : Icons.check_circle_outline_rounded,
                          size: 18,
                        ),
                        label: Text(
                          task.isCompleted ? 'Reopen' : 'Complete',
                        ),
                        onPressed: () =>
                            context.read<TaskCubit>().toggleCompletion(task),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _relativeDueLabel(DateTime dueDate, DateTime now) {
    final today = DateUtils.dateOnly(now);
    final target = DateUtils.dateOnly(dueDate);
    final diff = target.difference(today).inDays;
    if (diff == 0) return 'Due today';
    if (diff == 1) return 'Due tomorrow';
    if (diff == -1) return '1 day ago';
    if (diff < 0) return '${-diff} days overdue';
    if (diff <= 7) return 'In $diff days';
    return DateFormat('EEEE').format(dueDate);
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
        color: AppTheme.cardSurface(context).withValues(alpha: 0.9),
        shape: CircleBorder(
          side: BorderSide(color: AppTheme.surfaceBorder(context)),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => Navigator.of(context).pop(),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(
              Icons.arrow_back_rounded,
              size: 20,
              color: cs.onSurface,
            ),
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
            priorityColor.withValues(alpha: isDark ? 0.22 : 0.14),
            priorityColor.withValues(alpha: isDark ? 0.05 : 0.03),
          ],
        ),
        border: Border(
          bottom: BorderSide(color: AppTheme.surfaceBorder(context)),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -20,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: priorityColor.withValues(alpha: isDark ? 0.08 : 0.07),
              ),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 76, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        PriorityBadge(priority: task.priority),
                        _Chip(
                          label: task.isCompleted ? 'Completed' : 'Pending',
                          fg: task.isCompleted
                              ? AppTheme.priorityLow
                              : cs.onSecondaryContainer,
                          bg: task.isCompleted
                              ? AppTheme.priorityLow
                                  .withValues(alpha: isDark ? 0.2 : 0.12)
                              : cs.secondaryContainer,
                          icon: task.isCompleted
                              ? Icons.check_circle_rounded
                              : Icons.pending_rounded,
                        ),
                        if (isOverdue)
                          _Chip(
                            label: 'Overdue',
                            fg: cs.onErrorContainer,
                            bg: cs.errorContainer,
                            icon: Icons.warning_amber_rounded,
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      task.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tt.headlineSmall?.copyWith(
                        color: task.isCompleted
                            ? cs.onSurfaceVariant
                            : cs.onSurface,
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 8),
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
                            fontWeight:
                                isOverdue ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.cardSurface(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.surfaceBorder(context)),
        boxShadow: isDark
            ? const []
            : [
                BoxShadow(
                  color: cs.shadow.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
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
                child: Icon(icon, size: 15, color: cs.onPrimaryContainer),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: tt.labelMedium?.copyWith(
                  color: cs.onSurface,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.1,
                ),
              ),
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
    this.subtitle,
    this.valueColor,
    this.trailing,
  });
  final IconData icon;
  final String label;
  final String value;
  final String? subtitle;
  final Color? valueColor;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Row(
      children: [
        Icon(icon, size: 17, color: cs.onSurfaceVariant),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
              Text(
                value,
                style: tt.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? cs.onSurface,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: tt.bodySmall?.copyWith(
                    color: valueColor ?? cs.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}
