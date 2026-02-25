import 'package:task_manager_app/features/tasks/domain/entities/task.dart';

Task buildTask({
  String id = 'task-1',
  String title = 'Sample Task',
  String description = 'Sample description',
  bool isCompleted = false,
  DateTime? createdAt,
  DateTime? updatedAt,
  String? category,
  DateTime? dueDate,
  bool shouldNotify = false,
}) {
  final baseCreatedAt = createdAt ?? DateTime(2026, 2, 25, 10);
  final baseUpdatedAt = updatedAt ?? baseCreatedAt;

  return Task(
    id: id,
    title: title,
    description: description,
    isCompleted: isCompleted,
    createdAt: baseCreatedAt,
    updatedAt: baseUpdatedAt,
    category: category,
    dueDate: dueDate,
    shouldNotify: shouldNotify,
  );
}
