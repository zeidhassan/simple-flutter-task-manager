import 'package:flutter/foundation.dart';
import 'package:task_manager_app/features/tasks/domain/entities/task.dart';

@immutable
class TaskListState {
  const TaskListState({
    required this.tasks,
    required this.isLoading,
    this.errorMessage,
  });

  final List<Task> tasks;
  final bool isLoading;
  final String? errorMessage;

  factory TaskListState.initial() {
    return const TaskListState(tasks: [], isLoading: true);
  }

  TaskListState copyWith({
    List<Task>? tasks,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TaskListState(
      tasks: tasks ?? this.tasks,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
