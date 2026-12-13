import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:task_manager/core/theme/app_theme.dart';
import 'package:task_manager/features/tasks/domain/entities/task.dart';
import 'package:task_manager/features/tasks/presentation/widgets/priority_badge.dart';

enum _TaskAction { edit, delete }

class TaskCard extends StatelessWidget {
  const TaskCard({
    required this.task,
    required this.onToggle,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  Color _priorityAccent(bool isDark) => switch (task.priority) {
        TaskPriority.low => AppTheme.priorityLow,
        TaskPriority.medium => AppTheme.priorityMedium,
        TaskPriority.high => AppTheme.priorityHigh,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isOverdue = task.isOverdue(DateTime.now());
    final accent = _priorityAccent(isDark);

    return Opacity(
      opacity: task.isCompleted ? 0.6 : 1.0,
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Left priority accent strip ───────────────────────────
                  Container(width: 4, color: accent),

                  // ── Main content ─────────────────────────────────────────
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Overdue banner ────────────────────────────────
                          if (isOverdue) ...[
                            Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: cs.errorContainer,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.warning_amber_rounded,
                                      size: 13, color: cs.onErrorContainer),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Overdue',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: cs.onErrorContainer,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          // ── Title row ─────────────────────────────────────
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Checkbox
                              GestureDetector(
                                key: const Key('task_toggle'),
                                onTap: onToggle,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 22,
                                  height: 22,
                                  margin:
                                      const EdgeInsets.only(top: 1, right: 10),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: task.isCompleted
                                        ? cs.primary
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: task.isCompleted
                                          ? cs.primary
                                          : cs.outline,
                                      width: 2,
                                    ),
                                  ),
                                  child: task.isCompleted
                                      ? Icon(Icons.check,
                                          size: 14, color: cs.onPrimary)
                                      : null,
                                ),
                              ),

                              // Title + description
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      task.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.titleSmall!.copyWith(
                                        decoration: task.isCompleted
                                            ? TextDecoration.lineThrough
                                            : null,
                                        color: task.isCompleted
                                            ? cs.onSurfaceVariant
                                            : cs.onSurface,
                                        height: 1.3,
                                      ),
                                    ),
                                    if (task.description.isNotEmpty) ...[
                                      const SizedBox(height: 3),
                                      Text(
                                        task.description,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodySmall!
                                            .copyWith(
                                                color: cs.onSurfaceVariant),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          // ── Meta row ──────────────────────────────────────
                          Row(
                            children: [
                              PriorityBadge(
                                  priority: task.priority, small: true),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.calendar_today_outlined,
                                size: 12,
                                color:
                                    isOverdue ? cs.error : cs.onSurfaceVariant,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                DateFormat.MMMd().format(task.dueDate),
                                style: theme.textTheme.bodySmall!.copyWith(
                                  color: isOverdue
                                      ? cs.error
                                      : cs.onSurfaceVariant,
                                  fontWeight:
                                      isOverdue ? FontWeight.w600 : null,
                                ),
                              ),
                              const Spacer(),
                              // Status pill
                              _StatusPill(isCompleted: task.isCompleted),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ── Context menu ──────────────────────────────────────────
                  PopupMenuButton<_TaskAction>(
                    tooltip: 'Task options',
                    iconSize: 20,
                    icon: Icon(Icons.more_vert, color: cs.onSurfaceVariant),
                    onSelected: (action) {
                      switch (action) {
                        case _TaskAction.edit:
                          onEdit();
                        case _TaskAction.delete:
                          onDelete();
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: _TaskAction.edit,
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 18),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: _TaskAction.delete,
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline,
                                size: 18, color: AppTheme.priorityHigh),
                            SizedBox(width: 8),
                            Text('Delete',
                                style: TextStyle(color: AppTheme.priorityHigh)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.isCompleted});
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isCompleted
            ? cs.primaryContainer
            : cs.secondaryContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isCompleted ? 'Done' : 'Pending',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isCompleted ? cs.onPrimaryContainer : cs.onSecondaryContainer,
        ),
      ),
    );
  }
}
