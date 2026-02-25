import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:task_manager_app/core/constants/hive_boxes.dart';
import 'package:task_manager_app/features/tasks/data/datasources/task_local_data_source.dart';
import 'package:task_manager_app/features/tasks/data/repositories/hive_task_repository.dart';
import 'package:task_manager_app/features/tasks/domain/repositories/task_repository.dart';

import '../../../helpers/hive_test_setup.dart';
import '../../../helpers/test_data_builders.dart';

void main() {
  group('HiveTaskRepository', () {
    late Directory directory;
    late Box<dynamic> box;
    late TaskRepository repository;

    setUp(() async {
      directory = await setUpTestHive();
      box = await Hive.openBox<dynamic>(tasksBoxName);
      repository = HiveTaskRepository(TaskLocalDataSource(box));
    });

    tearDown(() async {
      await tearDownTestHive(directory);
    });

    test('saves and returns tasks', () async {
      final task = buildTask();

      await repository.saveTask(task);
      final tasks = await repository.getAllTasks();

      expect(tasks, [task]);
    });

    test('persists category, due date, and reminder fields', () async {
      final task = buildTask(
        category: 'Work',
        dueDate: DateTime(2026, 3, 1, 9, 30),
        shouldNotify: true,
      );

      await repository.saveTask(task);
      final tasks = await repository.getAllTasks();

      expect(tasks.single.category, 'Work');
      expect(tasks.single.dueDate, DateTime(2026, 3, 1, 9, 30));
      expect(tasks.single.shouldNotify, isTrue);
    });

    test('updates existing task by id', () async {
      final original = buildTask(title: 'Before');
      final updated = original.copyWith(title: 'After');

      await repository.saveTask(original);
      await repository.saveTask(updated);
      final tasks = await repository.getAllTasks();

      expect(tasks, [updated]);
    });

    test('deletes tasks', () async {
      final task = buildTask();
      await repository.saveTask(task);

      await repository.deleteTask(task.id);
      final tasks = await repository.getAllTasks();

      expect(tasks, isEmpty);
    });
  });
}
