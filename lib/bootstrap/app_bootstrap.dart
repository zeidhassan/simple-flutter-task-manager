import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager_app/app/app.dart';
import 'package:task_manager_app/bootstrap/hive_bootstrap.dart';

Future<void> bootstrapApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeHive();

  runApp(const ProviderScope(child: TaskManagerApp()));
}
