import 'package:hive/hive.dart';
import 'package:task_manager_app/features/tasks/data/models/task_record.dart';

class TaskLocalDataSource {
  const TaskLocalDataSource(this._box);

  final Box<dynamic> _box;

  Future<List<TaskRecord>> readAll() async {
    final records = <TaskRecord>[];

    for (final value in _box.values) {
      if (value is Map) {
        try {
          records.add(TaskRecord.fromMap(value));
        } catch (_) {
          // Skip corrupted entries to keep the app usable.
        }
      }
    }

    return records;
  }

  Future<void> save(TaskRecord record) {
    return _box.put(record.id, record.toMap());
  }

  Future<void> delete(String taskId) {
    return _box.delete(taskId);
  }
}
