import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager_app/features/tasks/application/providers/task_providers.dart';
import 'package:task_manager_app/features/tasks/domain/entities/task.dart';

final taskSearchQueryProvider = StateProvider<String>((ref) => '');

final filteredTasksProvider = Provider<List<Task>>((ref) {
  final state = ref.watch(taskListControllerProvider);
  final query = ref.watch(taskSearchQueryProvider);

  final filtered = filterTasksForSearch(state.tasks, query);
  return sortTasksForDisplay(filtered);
});

List<Task> filterTasksForSearch(Iterable<Task> tasks, String query) {
  final normalized = query.trim().toLowerCase();
  if (normalized.isEmpty) {
    return List<Task>.from(tasks);
  }

  return tasks
      .where((task) {
        final title = task.title.toLowerCase();
        final description = task.description.toLowerCase();
        final category = task.category?.toLowerCase() ?? '';
        return title.contains(normalized) ||
            description.contains(normalized) ||
            category.contains(normalized);
      })
      .toList(growable: false);
}

List<Task> sortTasksForDisplay(Iterable<Task> tasks) {
  final sorted = List<Task>.from(tasks);
  sorted.sort((a, b) {
    if (a.isCompleted != b.isCompleted) {
      return a.isCompleted ? 1 : -1;
    }

    final aDue = a.dueDate;
    final bDue = b.dueDate;
    if (aDue != null && bDue != null) {
      final dueComparison = aDue.compareTo(bDue);
      if (dueComparison != 0) {
        return dueComparison;
      }
    } else if (aDue != null || bDue != null) {
      return aDue == null ? 1 : -1;
    }

    return b.updatedAt.compareTo(a.updatedAt);
  });
  return sorted;
}
