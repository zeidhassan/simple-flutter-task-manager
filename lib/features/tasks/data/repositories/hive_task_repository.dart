import 'package:task_manager_app/features/tasks/data/datasources/task_local_data_source.dart';
import 'package:task_manager_app/features/tasks/data/mappers/task_mapper.dart';
import 'package:task_manager_app/features/tasks/domain/entities/task.dart';
import 'package:task_manager_app/features/tasks/domain/repositories/task_repository.dart';

class HiveTaskRepository implements TaskRepository {
  const HiveTaskRepository(this._localDataSource);

  final TaskLocalDataSource _localDataSource;

  @override
  Future<void> deleteTask(String taskId) {
    return _localDataSource.delete(taskId);
  }

  @override
  Future<List<Task>> getAllTasks() async {
    final records = await _localDataSource.readAll();
    return records.map(TaskMapper.toDomain).toList(growable: false);
  }

  @override
  Future<void> saveTask(Task task) {
    return _localDataSource.save(TaskMapper.toRecord(task));
  }
}
