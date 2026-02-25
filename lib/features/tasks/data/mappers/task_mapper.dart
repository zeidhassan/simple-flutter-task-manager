import 'package:task_manager_app/features/tasks/data/models/task_record.dart';
import 'package:task_manager_app/features/tasks/domain/entities/task.dart';

class TaskMapper {
  TaskMapper._();

  static Task toDomain(TaskRecord record) {
    return Task(
      id: record.id,
      title: record.title,
      description: record.description,
      isCompleted: record.isCompleted,
      createdAt: DateTime.fromMillisecondsSinceEpoch(record.createdAtMillis),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(record.updatedAtMillis),
      category: record.category,
      dueDate: record.dueDateMillis == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(record.dueDateMillis!),
      shouldNotify: record.shouldNotify,
    );
  }

  static TaskRecord toRecord(Task task) {
    return TaskRecord(
      id: task.id,
      title: task.title,
      description: task.description,
      isCompleted: task.isCompleted,
      createdAtMillis: task.createdAt.millisecondsSinceEpoch,
      updatedAtMillis: task.updatedAt.millisecondsSinceEpoch,
      category: task.category,
      dueDateMillis: task.dueDate?.millisecondsSinceEpoch,
      shouldNotify: task.shouldNotify,
    );
  }
}
