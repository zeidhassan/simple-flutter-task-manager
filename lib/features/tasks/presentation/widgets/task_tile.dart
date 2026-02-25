import 'package:flutter/material.dart';
import 'package:task_manager_app/core/utils/date_formatters.dart';
import 'package:task_manager_app/features/tasks/domain/entities/task.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({
    required this.task,
    required this.onToggleCompletion,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final Task task;
  final ValueChanged<bool> onToggleCompletion;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titleStyle = theme.textTheme.titleMedium;
    final createdText = 'Created ${formatTaskDate(task.createdAt)}';
    final descriptionText = task.description.trim();
    final category = task.category?.trim();
    final dueDate = task.dueDate;
    final isOverdue = task.isOverdue;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (value) => onToggleCompletion(value ?? false),
        ),
        title: Text(
          task.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: titleStyle?.copyWith(
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
            color: task.isCompleted ? theme.colorScheme.onSurfaceVariant : null,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (descriptionText.isNotEmpty)
                Text(
                  descriptionText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              if (descriptionText.isNotEmpty) const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Chip(
                    label: Text(task.isCompleted ? 'Completed' : 'Pending'),
                    visualDensity: VisualDensity.compact,
                    backgroundColor: task.isCompleted
                        ? Colors.green.withValues(alpha: 0.15)
                        : theme.colorScheme.surfaceContainerHighest,
                    side: BorderSide.none,
                  ),
                  if (category != null && category.isNotEmpty)
                    Chip(
                      label: Text(category),
                      avatar: const Icon(Icons.category_outlined, size: 16),
                      visualDensity: VisualDensity.compact,
                      side: BorderSide.none,
                    ),
                  if (task.hasReminder)
                    Chip(
                      label: const Text('Reminder'),
                      avatar: const Icon(
                        Icons.notifications_active_outlined,
                        size: 16,
                      ),
                      visualDensity: VisualDensity.compact,
                      side: BorderSide.none,
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                createdText,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (dueDate != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      isOverdue ? Icons.warning_amber_rounded : Icons.schedule,
                      size: 16,
                      color: isOverdue
                          ? theme.colorScheme.error
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${isOverdue ? 'Overdue' : 'Due'} ${formatTaskDateTime(dueDate)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isOverdue
                              ? theme.colorScheme.error
                              : theme.colorScheme.onSurfaceVariant,
                          fontWeight: isOverdue ? FontWeight.w600 : null,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Edit task',
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Delete task',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
        onTap: onEdit,
      ),
    );
  }
}
