import 'package:flutter/material.dart';
import 'package:task_manager/core/theme/app_theme.dart';
import 'package:task_manager/features/tasks/domain/entities/task.dart';

/// A compact pill badge that shows priority with color-coded background.
class PriorityBadge extends StatelessWidget {
  const PriorityBadge({required this.priority, this.small = false, super.key});

  final TaskPriority priority;

  /// When [small] is true, renders a tighter version for use inside cards.
  final bool small;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final (fg, bg, icon) = switch (priority) {
      TaskPriority.low => (
          AppTheme.priorityLow,
          isDark ? AppTheme.priorityLowBgDark : AppTheme.priorityLowBg,
          Icons.arrow_downward_rounded,
        ),
      TaskPriority.medium => (
          AppTheme.priorityMedium,
          isDark ? AppTheme.priorityMediumBgDark : AppTheme.priorityMediumBg,
          Icons.remove_rounded,
        ),
      TaskPriority.high => (
          AppTheme.priorityHigh,
          isDark ? AppTheme.priorityHighBgDark : AppTheme.priorityHighBg,
          Icons.arrow_upward_rounded,
        ),
    };

    final double iconSize = small ? 12 : 14;
    final double fontSize = small ? 11 : 12;
    final padding = small
        ? const EdgeInsets.symmetric(horizontal: 8, vertical: 3)
        : const EdgeInsets.symmetric(horizontal: 10, vertical: 4);

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: isDark ? fg.withValues(alpha: 0.16) : bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: fg.withValues(alpha: isDark ? 0.3 : 0.18),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize, color: fg),
          const SizedBox(width: 3),
          Text(
            priority.label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: fg,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}
