import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:task_manager_app/core/constants/hive_boxes.dart';
import 'package:task_manager_app/features/tasks/application/controllers/task_list_controller.dart';
import 'package:task_manager_app/features/tasks/application/state/task_list_state.dart';
import 'package:task_manager_app/features/tasks/data/datasources/task_local_data_source.dart';
import 'package:task_manager_app/features/tasks/data/repositories/hive_task_repository.dart';
import 'package:task_manager_app/features/tasks/data/services/local_task_notification_service.dart';
import 'package:task_manager_app/features/tasks/domain/repositories/task_repository.dart';
import 'package:task_manager_app/features/tasks/domain/services/task_notification_service.dart';
import 'package:uuid/uuid.dart';

final tasksBoxProvider = Provider<Box<dynamic>>(
  (ref) => Hive.box<dynamic>(tasksBoxName),
);

final taskLocalDataSourceProvider = Provider<TaskLocalDataSource>(
  (ref) => TaskLocalDataSource(ref.watch(tasksBoxProvider)),
);

final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => HiveTaskRepository(ref.watch(taskLocalDataSourceProvider)),
);

final taskNotificationServiceProvider = Provider<TaskNotificationService>(
  (ref) => LocalTaskNotificationService(),
);

final uuidProvider = Provider<Uuid>((ref) => const Uuid());

final taskListControllerProvider =
    StateNotifierProvider<TaskListController, TaskListState>(
      (ref) => TaskListController(
        ref.watch(taskRepositoryProvider),
        ref.watch(uuidProvider),
        ref.watch(taskNotificationServiceProvider),
      ),
    );
