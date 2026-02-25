import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

Future<Directory> setUpTestHive() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final directory = await Directory.systemTemp.createTemp(
    'task_manager_app_hive_test_',
  );
  Hive.init(directory.path);
  return directory;
}

Future<void> tearDownTestHive(Directory directory) async {
  await Hive.close();
  if (await directory.exists()) {
    await directory.delete(recursive: true);
  }
}
