import 'package:flutter/foundation.dart';

@immutable
class Task {
  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.createdAt,
    required this.updatedAt,
    this.category,
    this.dueDate,
    this.shouldNotify = false,
  });

  static const Object _unset = Object();

  final String id;
  final String title;
  final String description;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? category;
  final DateTime? dueDate;
  final bool shouldNotify;

  bool get hasReminder => shouldNotify && dueDate != null;

  bool get isOverdue =>
      !isCompleted && dueDate != null && dueDate!.isBefore(DateTime.now());

  Task copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
    Object? category = _unset,
    Object? dueDate = _unset,
    bool? shouldNotify,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      category: identical(category, _unset)
          ? this.category
          : category as String?,
      dueDate: identical(dueDate, _unset) ? this.dueDate : dueDate as DateTime?,
      shouldNotify: shouldNotify ?? this.shouldNotify,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Task &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.isCompleted == isCompleted &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.category == category &&
        other.dueDate == dueDate &&
        other.shouldNotify == shouldNotify;
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    isCompleted,
    createdAt,
    updatedAt,
    category,
    dueDate,
    shouldNotify,
  );
}
