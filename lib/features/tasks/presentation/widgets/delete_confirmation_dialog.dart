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
    builder: (dialogContext) => AlertDialog(
      icon: const Icon(
        Icons.delete_forever_rounded,
        size: 36,
        color: AppTheme.priorityHigh,
      ),
      title: const Text('Delete task?'),
      titleTextStyle: Theme.of(dialogContext).textTheme.titleLarge,
      content: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: Theme.of(dialogContext).textTheme.bodyMedium,
          children: [
            const TextSpan(text: '"'),
            TextSpan(
              text: task.title,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const TextSpan(text: '" will be permanently removed.'),
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(120, 44),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text('Cancel'),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.priorityHigh,
            foregroundColor: Colors.white,
            minimumSize: const Size(120, 44),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (confirmed != true) return false;
  return cubit.deleteTask(task.id);
}
