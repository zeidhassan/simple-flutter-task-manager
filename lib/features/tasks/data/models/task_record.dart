import 'package:task_manager_app/core/errors/app_exceptions.dart';

class TaskRecord {
  const TaskRecord({
    required this.id,
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.createdAtMillis,
    required this.updatedAtMillis,
    required this.shouldNotify,
    this.category,
    this.dueDateMillis,
  });

  final String id;
  final String title;
  final String description;
  final bool isCompleted;
  final int createdAtMillis;
  final int updatedAtMillis;
  final String? category;
  final int? dueDateMillis;
  final bool shouldNotify;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'createdAtMillis': createdAtMillis,
      'updatedAtMillis': updatedAtMillis,
      'category': category,
      'dueDateMillis': dueDateMillis,
      'shouldNotify': shouldNotify,
    };
  }

  factory TaskRecord.fromMap(Map<dynamic, dynamic> map) {
    final id = map['id'];
    final title = map['title'];
    final description = map['description'];
    final isCompleted = map['isCompleted'];
    final createdAtMillis = map['createdAtMillis'];
    final updatedAtMillis = map['updatedAtMillis'];
    final category = map['category'];
    final dueDateMillis = map['dueDateMillis'];
    final shouldNotify = map['shouldNotify'];

    if (id is! String ||
        title is! String ||
        description is! String ||
        isCompleted is! bool ||
        createdAtMillis is! int ||
        updatedAtMillis is! int ||
        (category != null && category is! String) ||
        (dueDateMillis != null && dueDateMillis is! int) ||
        (shouldNotify != null && shouldNotify is! bool)) {
      throw const DataParsingException('Invalid task record shape in storage.');
    }

    return TaskRecord(
      id: id,
      title: title,
      description: description,
      isCompleted: isCompleted,
      createdAtMillis: createdAtMillis,
      updatedAtMillis: updatedAtMillis,
      category: category as String?,
      dueDateMillis: dueDateMillis as int?,
      shouldNotify: shouldNotify as bool? ?? false,
    );
  }
}
