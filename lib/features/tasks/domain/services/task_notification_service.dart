import 'package:task_manager_app/features/tasks/domain/entities/task.dart';

abstract class TaskNotificationService {
  Future<void> syncTaskReminder(Task task);

  Future<void> cancelTaskReminder(String taskId);
}

class NoopTaskNotificationService implements TaskNotificationService {
  const NoopTaskNotificationService();

  @override
  Future<void> cancelTaskReminder(String taskId) async {}

  @override
  Future<void> syncTaskReminder(Task task) async {}
}
