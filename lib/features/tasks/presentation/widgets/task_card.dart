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

  Color get _priorityAccent => switch (task.priority) {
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
    final accent = task.isCompleted ? cs.outlineVariant : _priorityAccent;

    final borderColor = isOverdue
        ? cs.error.withValues(alpha: isDark ? 0.5 : 0.35)
        : AppTheme.surfaceBorder(context);

    final cardColor = task.isCompleted
        ? (isDark ? AppTheme.darkScaffold : const Color(0xFFFAFBFD))
        : AppTheme.cardSurface(context);

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 220),
      opacity: task.isCompleted ? 0.68 : 1.0,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
          boxShadow: isDark || task.isCompleted
              ? const []
              : [
                  BoxShadow(
                    color: cs.shadow.withValues(alpha: 0.035),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 12, 6, 12),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── Rounded left priority indicator pill ──────────────
                    Container(
                      width: 4,
                      margin: const EdgeInsets.symmetric(vertical: 2),
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // ── Main content ───────────────────────────────────────
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Completion toggle
                              GestureDetector(
                                key: const Key('task_toggle'),
                                behavior: HitTestBehavior.opaque,
                                onTap: onToggle,
                                child: Padding(
                                  padding:
                                      const EdgeInsets.only(top: 1, right: 10),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    curve: Curves.easeOutCubic,
                                    width: 22,
                                    height: 22,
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
                                        ? Icon(
                                            Icons.check_rounded,
                                            size: 14,
                                            color: cs.onPrimary,
                                          )
                                        : null,
                                  ),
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
                                        fontWeight: FontWeight.w700,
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
                                        style:
                                            theme.textTheme.bodySmall!.copyWith(
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),

                              // Compact context menu
                              PopupMenuButton<_TaskAction>(
                                tooltip: 'Task options',
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                                iconSize: 19,
                                icon: Icon(
                                  Icons.more_horiz_rounded,
                                  color: cs.onSurfaceVariant,
                                ),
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
                                        Icon(
                                          Icons.delete_outline,
                                          size: 18,
                                          color: AppTheme.priorityHigh,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          'Delete',
                                          style: TextStyle(
                                            color: AppTheme.priorityHigh,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          // ── Metadata row ─────────────────────────────────
                          Row(
                            children: [
                              PriorityBadge(
                                priority: task.priority,
                                small: true,
                              ),
                              const SizedBox(width: 6),
                              _DateChip(
                                date: task.dueDate,
                                isOverdue: isOverdue,
                              ),
                              if (isOverdue) ...[
                                const SizedBox(width: 6),
                                _OverdueTag(),
                              ],
                              const Spacer(),
                              _StatusPill(isCompleted: task.isCompleted),
                              const SizedBox(width: 6),
                            ],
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
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({required this.date, required this.isOverdue});

  final DateTime date;
  final bool isOverdue;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fg = isOverdue ? cs.error : cs.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: isOverdue
            ? cs.errorContainer.withValues(alpha: 0.45)
            : cs.surfaceContainerHighest.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.calendar_today_rounded, size: 11, color: fg),
          const SizedBox(width: 4),
          Text(
            DateFormat.MMMd().format(date),
            style: TextStyle(
              fontSize: 11,
              fontWeight: isOverdue ? FontWeight.w700 : FontWeight.w500,
              color: fg,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _OverdueTag extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: cs.errorContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 11,
            color: cs.onErrorContainer,
          ),
          const SizedBox(width: 3),
          Text(
            'Overdue',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: cs.onErrorContainer,
              height: 1,
            ),
          ),
        ],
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isCompleted
            ? AppTheme.priorityLow.withValues(alpha: isDark ? 0.2 : 0.12)
            : cs.secondaryContainer.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isCompleted ? 'Done' : 'Pending',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: isCompleted ? AppTheme.priorityLow : cs.onSecondaryContainer,
          height: 1,
        ),
      ),
    );
  }
}
