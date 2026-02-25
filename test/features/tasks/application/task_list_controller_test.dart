import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager_app/features/tasks/application/controllers/task_list_controller.dart';
import 'package:task_manager_app/features/tasks/domain/entities/task.dart';
import 'package:task_manager_app/features/tasks/domain/repositories/task_repository.dart';
import 'package:uuid/uuid.dart';

import '../../../helpers/fake_task_notification_service.dart';
import '../../../helpers/test_data_builders.dart';

void main() {
  group('TaskListController', () {
    late _InMemoryTaskRepository repository;
    late FakeTaskNotificationService notificationService;
    late TaskListController controller;

    setUp(() async {
      repository = _InMemoryTaskRepository();
      notificationService = FakeTaskNotificationService();
      controller = TaskListController(
        repository,
        const Uuid(),
        notificationService,
      );
      await controller.loadTasks();
    });

    test('loads tasks from repository', () async {
      final task = buildTask();
      repository.seed([task]);

      await controller.loadTasks();

      expect(controller.state.tasks, [task]);
      expect(controller.state.isLoading, isFalse);
    });

    test(
      'adds, updates, toggles, and deletes task with reminder sync',
      () async {
        final dueDate = DateTime(2026, 3, 2, 12);

        await controller.addTask(
          title: 'Task A',
          description: 'Desc',
          category: 'Work',
          dueDate: dueDate,
          shouldNotify: true,
        );
        expect(controller.state.tasks, hasLength(1));

        final created = controller.state.tasks.single;
        expect(created.title, 'Task A');
        expect(created.isCompleted, isFalse);
        expect(created.category, 'Work');
        expect(created.dueDate, dueDate);
        expect(created.shouldNotify, isTrue);
        expect(notificationService.syncedTasks, isNotEmpty);

        await controller.updateTask(
          created,
          title: 'Task A+',
          description: 'Desc+',
          category: 'Study',
          dueDate: null,
          shouldNotify: false,
        );
        final updated = controller.state.tasks.single;
        expect(updated.title, 'Task A+');
        expect(updated.description, 'Desc+');
        expect(updated.createdAt, created.createdAt);
        expect(updated.category, 'Study');
        expect(updated.dueDate, isNull);
        expect(updated.shouldNotify, isFalse);

        await controller.toggleCompletion(updated.id, true);
        expect(controller.state.tasks.single.isCompleted, isTrue);

        await controller.deleteTask(updated.id);
        expect(controller.state.tasks, isEmpty);
        expect(notificationService.cancelledTaskIds, contains(updated.id));
      },
    );
  });
}

class _InMemoryTaskRepository implements TaskRepository {
  final Map<String, Task> _store = <String, Task>{};

  void seed(List<Task> tasks) {
    _store
      ..clear()
      ..addEntries(tasks.map((task) => MapEntry(task.id, task)));
  }

  @override
  Future<void> deleteTask(String taskId) async {
    _store.remove(taskId);
  }

  @override
  Future<List<Task>> getAllTasks() async {
    return _store.values.toList(growable: false);
  }

  @override
  Future<void> saveTask(Task task) async {
    _store[task.id] = task;
  }
}
