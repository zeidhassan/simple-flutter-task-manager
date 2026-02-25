import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager_app/features/tasks/application/state/task_list_state.dart';
import 'package:task_manager_app/features/tasks/domain/entities/task.dart';
import 'package:task_manager_app/features/tasks/domain/repositories/task_repository.dart';
import 'package:task_manager_app/features/tasks/domain/services/task_notification_service.dart';
import 'package:uuid/uuid.dart';

class TaskListController extends StateNotifier<TaskListState> {
  TaskListController(this._repository, this._uuid, this._notificationService)
    : super(TaskListState.initial()) {
    unawaited(loadTasks());
  }

  final TaskRepository _repository;
  final Uuid _uuid;
  final TaskNotificationService _notificationService;

  Future<void> loadTasks() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final tasks = await _repository.getAllTasks();
      state = state.copyWith(tasks: tasks, isLoading: false, clearError: true);
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load tasks.',
      );
    }
  }

  Future<void> addTask({
    required String title,
    required String description,
    String? category,
    DateTime? dueDate,
    bool shouldNotify = false,
  }) async {
    final now = DateTime.now();
    final task = Task(
      id: _uuid.v4(),
      title: title.trim(),
      description: description.trim(),
      isCompleted: false,
      createdAt: now,
      updatedAt: now,
      category: _normalizeCategory(category),
      dueDate: dueDate,
      shouldNotify: shouldNotify && dueDate != null,
    );

    await _repository.saveTask(task);
    await _syncReminderSafely(task);
    await _refreshTasks();
  }

  Future<void> updateTask(
    Task original, {
    required String title,
    required String description,
    String? category,
    DateTime? dueDate,
    bool shouldNotify = false,
  }) async {
    final updated = original.copyWith(
      title: title.trim(),
      description: description.trim(),
      updatedAt: DateTime.now(),
      category: _normalizeCategory(category),
      dueDate: dueDate,
      shouldNotify: shouldNotify && dueDate != null,
    );

    await _repository.saveTask(updated);
    await _syncReminderSafely(updated);
    await _refreshTasks();
  }

  Future<void> toggleCompletion(String taskId, bool isCompleted) async {
    final current = state.tasks;
    final index = current.indexWhere((task) => task.id == taskId);
    if (index == -1) {
      return;
    }

    final updated = current[index].copyWith(
      isCompleted: isCompleted,
      updatedAt: DateTime.now(),
    );

    await _repository.saveTask(updated);
    await _syncReminderSafely(updated);
    await _refreshTasks();
  }

  Future<void> deleteTask(String taskId) async {
    await _repository.deleteTask(taskId);
    await _cancelReminderSafely(taskId);
    await _refreshTasks();
  }

  Future<void> _refreshTasks() async {
    try {
      final tasks = await _repository.getAllTasks();
      state = state.copyWith(tasks: tasks, isLoading: false, clearError: true);
    } catch (_) {
      state = state.copyWith(errorMessage: 'Failed to refresh tasks.');
    }
  }

  String? _normalizeCategory(String? category) {
    final trimmed = category?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }

  Future<void> _syncReminderSafely(Task task) async {
    try {
      await _notificationService.syncTaskReminder(task);
    } catch (_) {
      // Do not block CRUD if notifications fail on the current platform/device.
    }
  }

  Future<void> _cancelReminderSafely(String taskId) async {
    try {
      await _notificationService.cancelTaskReminder(taskId);
    } catch (_) {
      // Do not block CRUD if notifications fail on the current platform/device.
    }
  }
}
