import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:task_manager_app/features/tasks/domain/entities/task.dart';
import 'package:task_manager_app/features/tasks/domain/services/task_notification_service.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class LocalTaskNotificationService implements TaskNotificationService {
  LocalTaskNotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  Future<void>? _initializationFuture;
  bool _timezonesInitialized = false;

  static const String _channelId = 'task_due_reminders';
  static const String _channelName = 'Task Due Reminders';
  static const String _channelDescription =
      'Reminders for task due dates in the Task Manager app';

  @override
  Future<void> syncTaskReminder(Task task) async {
    if (!_supportsNotifications) {
      return;
    }

    await _ensureInitialized();

    final dueDate = task.dueDate;
    final shouldSchedule =
        task.shouldNotify && dueDate != null && !task.isCompleted;

    if (!shouldSchedule) {
      await cancelTaskReminder(task.id);
      return;
    }

    if (!dueDate.isAfter(DateTime.now())) {
      await cancelTaskReminder(task.id);
      return;
    }

    final notificationId = _notificationIdForTask(task.id);
    final dueAt = tz.TZDateTime.from(dueDate, tz.local);

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.max,
      priority: Priority.high,
    );

    await _plugin.zonedSchedule(
      notificationId,
      'Task due: ${task.title}',
      _buildBody(task),
      dueAt,
      const NotificationDetails(android: androidDetails),
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: task.id,
    );
  }

  @override
  Future<void> cancelTaskReminder(String taskId) async {
    if (!_supportsNotifications) {
      return;
    }

    await _ensureInitialized();
    await _plugin.cancel(_notificationIdForTask(taskId));
  }

  bool get _supportsNotifications {
    if (kIsWeb) {
      return false;
    }

    return defaultTargetPlatform == TargetPlatform.android;
  }

  Future<void> _ensureInitialized() {
    return _initializationFuture ??= _initialize();
  }

  Future<void> _initialize() async {
    await _initializeTimeZones();

    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );

    await _plugin.initialize(initializationSettings);

    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.requestNotificationsPermission();
  }

  Future<void> _initializeTimeZones() async {
    if (_timezonesInitialized) {
      return;
    }

    tz_data.initializeTimeZones();
    try {
      final timezone = await FlutterTimezone.getLocalTimezone();
      final location = tz.getLocation(timezone.identifier);
      tz.setLocalLocation(location);
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    _timezonesInitialized = true;
  }

  String _buildBody(Task task) {
    final category = task.category?.trim();
    if (category != null && category.isNotEmpty) {
      return 'Category: $category';
    }

    final description = task.description.trim();
    if (description.isNotEmpty) {
      return description;
    }

    return 'This task is due now.';
  }

  int _notificationIdForTask(String taskId) {
    var hash = 0x811C9DC5;
    for (final codeUnit in taskId.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }
}
