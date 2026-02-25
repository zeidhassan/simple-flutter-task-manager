import 'package:hive_flutter/hive_flutter.dart';
import 'package:task_manager_app/core/constants/hive_boxes.dart';

Future<void> initializeHive() async {
  await Hive.initFlutter();
  await Hive.openBox<dynamic>(tasksBoxName);
  await Hive.openBox<dynamic>(settingsBoxName);
}
