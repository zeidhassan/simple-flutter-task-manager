import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager_app/core/widgets/app_empty_state.dart';
import 'package:task_manager_app/core/widgets/app_error_view.dart';
import 'package:task_manager_app/features/settings/presentation/widgets/theme_toggle_button.dart';
import 'package:task_manager_app/features/tasks/application/providers/task_providers.dart';
import 'package:task_manager_app/features/tasks/application/providers/task_search_providers.dart';
import 'package:task_manager_app/features/tasks/domain/entities/task.dart';
import 'package:task_manager_app/features/tasks/presentation/dialogs/delete_task_confirmation_dialog.dart';
import 'package:task_manager_app/features/tasks/presentation/screens/task_form_screen.dart';
import 'package:task_manager_app/features/tasks/presentation/widgets/task_search_field.dart';
import 'package:task_manager_app/features/tasks/presentation/widgets/task_tile.dart';
import 'package:task_manager_app/shared/extensions/build_context_extensions.dart';

class TaskListScreen extends ConsumerStatefulWidget {
  const TaskListScreen({super.key});

  @override
  ConsumerState<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends ConsumerState<TaskListScreen> {
  late final TextEditingController _searchController;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(taskListControllerProvider);
    final tasks = ref.watch(filteredTasksProvider);
    final query = ref.watch(taskSearchQueryProvider);

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TaskSearchField(
                controller: _searchController,
                onChanged: (value) =>
                    ref.read(taskSearchQueryProvider.notifier).state = value,
                onClose: _closeSearch,
              )
            : const Text('Task Manager'),
        actions: [
          IconButton(
            tooltip: _isSearching ? 'Hide search' : 'Search tasks',
            onPressed: _isSearching ? _closeSearch : _openSearch,
            icon: Icon(_isSearching ? Icons.search_off : Icons.search),
          ),
          const ThemeToggleButton(),
        ],
      ),
      body: SafeArea(
        child: Builder(
          builder: (context) {
            if (state.isLoading && state.tasks.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.errorMessage != null && state.tasks.isEmpty) {
              return AppErrorView(
                message: state.errorMessage!,
                onRetry: () =>
                    ref.read(taskListControllerProvider.notifier).loadTasks(),
              );
            }

            if (tasks.isEmpty) {
              if (query.trim().isNotEmpty) {
                return const AppEmptyState(
                  title: 'No matching tasks',
                  message: 'Try a different search term.',
                  icon: Icons.search_off,
                );
              }

              return const AppEmptyState(
                title: 'No tasks yet',
                message: 'Tap the + button to add your first task.',
                icon: Icons.task_alt,
              );
            }

            return RefreshIndicator(
              onRefresh: () =>
                  ref.read(taskListControllerProvider.notifier).loadTasks(),
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 8, bottom: 88),
                itemCount: tasks.length,
                itemBuilder: (context, index) {
                  final task = tasks[index];
                  return TaskTile(
                    task: task,
                    onToggleCompletion: (value) => _toggleTask(task, value),
                    onEdit: () => _openTaskForm(task: task),
                    onDelete: () => _confirmAndDelete(task),
                  );
                },
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openTaskForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
    );
  }

  void _openSearch() {
    setState(() {
      _isSearching = true;
    });
  }

  void _closeSearch() {
    _searchController.clear();
    ref.read(taskSearchQueryProvider.notifier).state = '';
    setState(() {
      _isSearching = false;
    });
  }

  Future<void> _openTaskForm({Task? task}) async {
    final result = await Navigator.of(context).push<TaskFormResult>(
      MaterialPageRoute<TaskFormResult>(
        builder: (context) => TaskFormScreen(task: task),
      ),
    );

    if (!mounted || result == null) {
      return;
    }

    final message = switch (result) {
      TaskFormResult.created => 'Task added.',
      TaskFormResult.updated => 'Task updated.',
    };
    context.showAppSnackBar(message);
  }

  Future<void> _toggleTask(Task task, bool isCompleted) async {
    try {
      await ref
          .read(taskListControllerProvider.notifier)
          .toggleCompletion(task.id, isCompleted);
    } catch (_) {
      if (!mounted) {
        return;
      }
      context.showAppSnackBar('Failed to update task status.');
    }
  }

  Future<void> _confirmAndDelete(Task task) async {
    final shouldDelete = await showDeleteTaskConfirmationDialog(context, task);
    if (!shouldDelete) {
      return;
    }

    try {
      await ref.read(taskListControllerProvider.notifier).deleteTask(task.id);
      if (!mounted) {
        return;
      }
      context.showAppSnackBar('Task deleted.');
    } catch (_) {
      if (!mounted) {
        return;
      }
      context.showAppSnackBar('Failed to delete task.');
    }
  }
}
