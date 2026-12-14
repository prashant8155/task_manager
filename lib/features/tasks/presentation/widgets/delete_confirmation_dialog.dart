import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_manager/core/theme/app_theme.dart';
import 'package:task_manager/features/tasks/domain/entities/task.dart';
import 'package:task_manager/features/tasks/presentation/cubit/task_cubit.dart';

/// Asks for confirmation, then deletes the task.
/// Returns `true` when the task was successfully deleted.
Future<bool> confirmAndDeleteTask(BuildContext context, Task task) async {
  final cubit = context.read<TaskCubit>();
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final isDark = Theme.of(dialogContext).brightness == Brightness.dark;
      return AlertDialog(
        icon: Center(
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: isDark
                  ? AppTheme.priorityHighBgDark
                  : AppTheme.priorityHighBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.delete_forever_rounded,
              size: 28,
              color: AppTheme.priorityHigh,
            ),
          ),
        ),
        title: const Text('Delete task?', textAlign: TextAlign.center),
        titleTextStyle: Theme.of(dialogContext).textTheme.titleLarge,
        content: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(dialogContext).colorScheme.onSurfaceVariant,
                ),
            children: [
              const TextSpan(text: '"'),
              TextSpan(
                text: task.title,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Theme.of(dialogContext).colorScheme.onSurface,
                ),
              ),
              const TextSpan(text: '" will be permanently removed.'),
            ],
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actionsPadding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.priorityHigh,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Delete'),
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
  if (confirmed != true) return false;
  return cubit.deleteTask(task.id);
}
