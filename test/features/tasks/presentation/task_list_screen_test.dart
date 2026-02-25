import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager_app/features/settings/application/providers/settings_providers.dart';
import 'package:task_manager_app/features/settings/domain/entities/app_settings.dart';
import 'package:task_manager_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:task_manager_app/features/tasks/application/providers/task_providers.dart';
import 'package:task_manager_app/features/tasks/domain/entities/task.dart';
import 'package:task_manager_app/features/tasks/domain/repositories/task_repository.dart';
import 'package:task_manager_app/features/tasks/presentation/screens/task_list_screen.dart';
import 'package:uuid/uuid.dart';

import '../../../helpers/fake_task_notification_service.dart';
import '../../../helpers/test_data_builders.dart';

void main() {
  group('TaskListScreen', () {
    testWidgets('shows empty state when no tasks', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(taskRepository: _InMemoryTaskRepository()),
      );
      await tester.pumpAndSettle();

      expect(find.text('No tasks yet'), findsOneWidget);
      expect(find.text('Task Manager'), findsOneWidget);
    });

    testWidgets('search filters tasks and delete requires confirmation', (
      tester,
    ) async {
      final repository = _InMemoryTaskRepository(
        initialTasks: [
          buildTask(
            id: '1',
            title: 'Buy milk',
            description: 'Groceries',
            category: 'Shopping',
          ),
          buildTask(id: '2', title: 'Workout', description: 'Gym session'),
        ],
      );

      await tester.pumpWidget(_buildTestApp(taskRepository: repository));
      await tester.pumpAndSettle();

      expect(find.text('Buy milk'), findsOneWidget);
      expect(find.text('Workout'), findsOneWidget);
      expect(find.text('Shopping'), findsOneWidget);

      await tester.tap(find.byTooltip('Search tasks'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'shopping');
      await tester.pumpAndSettle();

      expect(find.text('Buy milk'), findsOneWidget);
      expect(find.text('Workout'), findsNothing);

      await tester.tap(find.byTooltip('Close search'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Delete task').first);
      await tester.pumpAndSettle();
      expect(find.text('Delete task?'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Delete task?'), findsNothing);
      expect(repository.tasks, hasLength(1));
    });

    testWidgets('adds task from the list screen', (tester) async {
      final repository = _InMemoryTaskRepository();

      await tester.pumpWidget(_buildTestApp(taskRepository: repository));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add Task'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, 'Read book');
      await tester.enterText(find.byType(TextFormField).last, 'Chapter 1');
      final saveTaskButton = find.byKey(const Key('task_form_save_button'));
      await tester.dragUntilVisible(
        saveTaskButton,
        find.byKey(const Key('task_form_scroll')),
        const Offset(0, -200),
      );
      await tester.tap(saveTaskButton);
      await tester.pumpAndSettle();

      expect(find.text('Read book'), findsOneWidget);
      expect(find.text('Task added.'), findsOneWidget);
      expect(repository.tasks, hasLength(1));
    });

    testWidgets('toggles task completion and persists theme toggle', (
      tester,
    ) async {
      final repository = _InMemoryTaskRepository(
        initialTasks: [
          buildTask(
            id: '1',
            title: 'Demo task',
            dueDate: DateTime(2026, 3, 3, 12),
            shouldNotify: true,
          ),
        ],
      );
      final settingsRepository = _FakeSettingsRepository();

      await tester.pumpWidget(
        _buildTestApp(
          taskRepository: repository,
          settingsRepository: settingsRepository,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Due'), findsOneWidget);
      expect(find.text('Reminder'), findsOneWidget);

      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();

      expect(repository.tasks.single.isCompleted, isTrue);
      expect(find.text('Completed'), findsOneWidget);

      await tester.tap(find.byTooltip('Switch to dark mode'));
      await tester.pumpAndSettle();

      expect(settingsRepository.savedModes, contains(ThemeMode.dark));
    });
  });
}

Widget _buildTestApp({
  required _InMemoryTaskRepository taskRepository,
  _FakeSettingsRepository? settingsRepository,
}) {
  final resolvedSettingsRepository =
      settingsRepository ?? _FakeSettingsRepository();
  return ProviderScope(
    overrides: [
      taskRepositoryProvider.overrideWithValue(taskRepository),
      taskNotificationServiceProvider.overrideWithValue(
        FakeTaskNotificationService(),
      ),
      settingsRepositoryProvider.overrideWithValue(resolvedSettingsRepository),
      uuidProvider.overrideWithValue(const Uuid()),
    ],
    child: const MaterialApp(home: TaskListScreen()),
  );
}

class _InMemoryTaskRepository implements TaskRepository {
  _InMemoryTaskRepository({List<Task>? initialTasks}) {
    if (initialTasks != null) {
      for (final task in initialTasks) {
        _store[task.id] = task;
      }
    }
  }

  final Map<String, Task> _store = <String, Task>{};

  List<Task> get tasks => _store.values.toList(growable: false);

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

class _FakeSettingsRepository implements SettingsRepository {
  ThemeMode _themeMode = ThemeMode.light;
  final List<ThemeMode> savedModes = <ThemeMode>[];

  @override
  Future<AppSettings> getSettings() async => AppSettings(themeMode: _themeMode);

  @override
  Future<void> saveThemeMode(ThemeMode themeMode) async {
    _themeMode = themeMode;
    savedModes.add(themeMode);
  }
}
