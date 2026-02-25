import 'package:flutter/material.dart';
import 'package:task_manager_app/features/tasks/domain/entities/task.dart';

class DeleteTaskConfirmationDialog extends StatelessWidget {
  const DeleteTaskConfirmationDialog({required this.task, super.key});

  final Task task;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Delete task?'),
      content: Text('Delete "${task.title}"? This action cannot be undone.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Delete'),
        ),
      ],
    );
  }
}

Future<bool> showDeleteTaskConfirmationDialog(
  BuildContext context,
  Task task,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => DeleteTaskConfirmationDialog(task: task),
  );

  return result ?? false;
}
