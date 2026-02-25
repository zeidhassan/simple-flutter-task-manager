import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager_app/features/tasks/application/providers/task_providers.dart';
import 'package:task_manager_app/features/tasks/domain/entities/task.dart';
import 'package:task_manager_app/features/tasks/domain/repositories/task_repository.dart';
import 'package:task_manager_app/features/tasks/presentation/screens/task_form_screen.dart';
import 'package:uuid/uuid.dart';

import '../../../helpers/fake_task_notification_service.dart';

void main() {
  group('TaskFormScreen', () {
    testWidgets('validates title as required', (tester) async {
      final repository = _InMemoryTaskRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            taskRepositoryProvider.overrideWithValue(repository),
            taskNotificationServiceProvider.overrideWithValue(
              FakeTaskNotificationService(),
            ),
            uuidProvider.overrideWithValue(const Uuid()),
          ],
          child: const MaterialApp(home: TaskFormScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save Task'));
      await tester.pump();

      expect(find.text('Title is required'), findsOneWidget);
      expect(repository.tasks, isEmpty);
    });

    testWidgets('saves a new task', (tester) async {
      final repository = _InMemoryTaskRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            taskRepositoryProvider.overrideWithValue(repository),
            taskNotificationServiceProvider.overrideWithValue(
              FakeTaskNotificationService(),
            ),
            uuidProvider.overrideWithValue(const Uuid()),
          ],
          child: const MaterialApp(home: TaskFormScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, 'Buy milk');
      await tester.enterText(find.byType(TextFormField).last, '2 liters');
      await tester.tap(find.text('Save Task'));
      await tester.pumpAndSettle();

      expect(repository.tasks, hasLength(1));
      expect(repository.tasks.single.title, 'Buy milk');
      expect(repository.tasks.single.description, '2 liters');
    });
  });
}

class _InMemoryTaskRepository implements TaskRepository {
  final List<Task> tasks = <Task>[];

  @override
  Future<void> deleteTask(String taskId) async {
    tasks.removeWhere((task) => task.id == taskId);
  }

  @override
  Future<List<Task>> getAllTasks() async => List<Task>.from(tasks);

  @override
  Future<void> saveTask(Task task) async {
    final index = tasks.indexWhere((existing) => existing.id == task.id);
    if (index == -1) {
      tasks.add(task);
      return;
    }
    tasks[index] = task;
  }
}
