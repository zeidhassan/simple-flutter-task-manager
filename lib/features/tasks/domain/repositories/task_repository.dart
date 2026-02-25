import 'package:task_manager_app/features/tasks/domain/entities/task.dart';

abstract class TaskRepository {
  Future<List<Task>> getAllTasks();

  Future<void> saveTask(Task task);

  Future<void> deleteTask(String taskId);
}
