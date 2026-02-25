import 'package:task_manager_app/features/tasks/domain/entities/task.dart';
import 'package:task_manager_app/features/tasks/domain/services/task_notification_service.dart';

class FakeTaskNotificationService implements TaskNotificationService {
  final List<Task> syncedTasks = <Task>[];
  final List<String> cancelledTaskIds = <String>[];

  @override
  Future<void> cancelTaskReminder(String taskId) async {
    cancelledTaskIds.add(taskId);
  }

  @override
  Future<void> syncTaskReminder(Task task) async {
    syncedTasks.add(task);
  }
}
