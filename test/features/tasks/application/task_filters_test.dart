import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager_app/features/tasks/application/providers/task_search_providers.dart';

import '../../../helpers/test_data_builders.dart';

void main() {
  group('task filters', () {
    test('sorts incomplete before complete and prioritizes due dates', () {
      final tasks = [
        buildTask(
          id: 'a',
          title: 'Completed newer',
          isCompleted: true,
          updatedAt: DateTime(2026, 2, 25, 12),
        ),
        buildTask(
          id: 'b',
          title: 'Pending older no due',
          isCompleted: false,
          updatedAt: DateTime(2026, 2, 25, 9),
        ),
        buildTask(
          id: 'c',
          title: 'Pending due sooner',
          isCompleted: false,
          dueDate: DateTime(2026, 2, 25, 14),
          updatedAt: DateTime(2026, 2, 25, 8),
        ),
        buildTask(
          id: 'd',
          title: 'Pending due later',
          isCompleted: false,
          dueDate: DateTime(2026, 2, 25, 16),
          updatedAt: DateTime(2026, 2, 25, 13),
        ),
      ];

      final sorted = sortTasksForDisplay(tasks);

      expect(sorted.map((task) => task.id).toList(), ['c', 'd', 'b', 'a']);
    });

    test('filters by title, description, and category case-insensitively', () {
      final tasks = [
        buildTask(
          id: 'a',
          title: 'Buy Milk',
          description: 'From market',
          category: 'Shopping',
        ),
        buildTask(id: 'b', title: 'Workout', description: 'Gym with coach'),
      ];

      expect(
        filterTasksForSearch(tasks, 'milk').map((task) => task.id).toList(),
        ['a'],
      );
      expect(
        filterTasksForSearch(tasks, 'COACH').map((task) => task.id).toList(),
        ['b'],
      );
      expect(
        filterTasksForSearch(tasks, 'shopping').map((task) => task.id).toList(),
        ['a'],
      );
      expect(filterTasksForSearch(tasks, ' ').length, 2);
    });
  });
}
