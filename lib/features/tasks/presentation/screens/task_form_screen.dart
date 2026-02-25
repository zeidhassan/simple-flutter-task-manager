import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager_app/core/utils/date_formatters.dart';
import 'package:task_manager_app/features/tasks/application/providers/task_providers.dart';
import 'package:task_manager_app/features/tasks/domain/entities/task.dart';
import 'package:task_manager_app/features/tasks/domain/entities/task_category_options.dart';
import 'package:task_manager_app/shared/extensions/build_context_extensions.dart';

enum TaskFormResult { created, updated }

class TaskFormScreen extends ConsumerStatefulWidget {
  const TaskFormScreen({this.task, super.key});

  final Task? task;

  bool get isEditMode => task != null;

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  bool _isSaving = false;
  String? _selectedCategory;
  DateTime? _selectedDueDate;
  bool _notifyOnDueDate = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task?.title ?? '');
    _descriptionController = TextEditingController(
      text: widget.task?.description ?? '',
    );
    _selectedCategory = widget.task?.category;
    _selectedDueDate = widget.task?.dueDate;
    _notifyOnDueDate = widget.task?.shouldNotify ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditMode = widget.isEditMode;
    final title = isEditMode ? 'Edit Task' : 'Add Task';
    final dueDateText = _selectedDueDate == null
        ? 'No due date set'
        : formatTaskDateTime(_selectedDueDate!);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            key: const Key('task_form_scroll'),
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'Enter task title',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Title is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                minLines: 4,
                maxLines: 6,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  hintText: 'Add details for this task',
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String?>(
                key: const Key('task_form_category_dropdown'),
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category (optional)',
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('No category'),
                  ),
                  ...taskCategoryOptions.map(
                    (category) => DropdownMenuItem<String?>(
                      value: category,
                      child: Text(category),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              Card(
                margin: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      key: const Key('task_form_due_date_tile'),
                      leading: const Icon(Icons.event_outlined),
                      title: const Text('Due date'),
                      subtitle: Text(dueDateText),
                      trailing: Wrap(
                        spacing: 4,
                        children: [
                          IconButton(
                            tooltip: 'Pick due date',
                            onPressed: _pickDueDateAndTime,
                            icon: const Icon(Icons.edit_calendar_outlined),
                          ),
                          if (_selectedDueDate != null)
                            IconButton(
                              tooltip: 'Clear due date',
                              onPressed: _clearDueDate,
                              icon: const Icon(Icons.clear),
                            ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile.adaptive(
                      key: const Key('task_form_reminder_switch'),
                      value: _selectedDueDate != null && _notifyOnDueDate,
                      onChanged: _selectedDueDate == null
                          ? null
                          : (value) {
                              setState(() {
                                _notifyOnDueDate = value;
                              });
                            },
                      secondary: const Icon(
                        Icons.notifications_active_outlined,
                      ),
                      title: const Text('Reminder notification'),
                      subtitle: Text(
                        _selectedDueDate == null
                            ? 'Set a due date first to enable reminders.'
                            : 'Send a local notification on this device at the due date.',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const Key('task_form_save_button'),
                onPressed: _isSaving ? null : _handleSave,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(_isSaving ? 'Saving...' : 'Save Task'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDueDateAndTime() async {
    final now = DateTime.now();
    final initial = _selectedDueDate ?? now.add(const Duration(hours: 1));

    final pickedDate = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
      initialDate: initial,
    );
    if (pickedDate == null || !mounted) {
      return;
    }

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (!mounted) {
      return;
    }

    final time = pickedTime ?? TimeOfDay.fromDateTime(initial);
    final dueDate = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      time.hour,
      time.minute,
    );

    setState(() {
      _selectedDueDate = dueDate;
    });
  }

  void _clearDueDate() {
    setState(() {
      _selectedDueDate = null;
      _notifyOnDueDate = false;
    });
  }

  Future<void> _handleSave() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate() || _isSaving) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final notifier = ref.read(taskListControllerProvider.notifier);

    try {
      if (widget.task == null) {
        await notifier.addTask(
          title: _titleController.text,
          description: _descriptionController.text,
          category: _selectedCategory,
          dueDate: _selectedDueDate,
          shouldNotify: _notifyOnDueDate,
        );
      } else {
        await notifier.updateTask(
          widget.task!,
          title: _titleController.text,
          description: _descriptionController.text,
          category: _selectedCategory,
          dueDate: _selectedDueDate,
          shouldNotify: _notifyOnDueDate,
        );
      }

      if (!mounted) {
        return;
      }

      Navigator.of(context).pop<TaskFormResult>(
        widget.task == null ? TaskFormResult.created : TaskFormResult.updated,
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      context.showAppSnackBar('Failed to save task.');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }
}
