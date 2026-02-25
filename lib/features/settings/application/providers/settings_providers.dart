import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:task_manager_app/core/constants/hive_boxes.dart';
import 'package:task_manager_app/features/settings/application/controllers/theme_controller.dart';
import 'package:task_manager_app/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:task_manager_app/features/settings/data/repositories/hive_settings_repository.dart';
import 'package:task_manager_app/features/settings/domain/repositories/settings_repository.dart';

final settingsBoxProvider = Provider<Box<dynamic>>(
  (ref) => Hive.box<dynamic>(settingsBoxName),
);

final settingsLocalDataSourceProvider = Provider<SettingsLocalDataSource>(
  (ref) => SettingsLocalDataSource(ref.watch(settingsBoxProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => HiveSettingsRepository(ref.watch(settingsLocalDataSourceProvider)),
);

final themeControllerProvider =
    StateNotifierProvider<ThemeController, ThemeMode>(
      (ref) => ThemeController(ref.watch(settingsRepositoryProvider)),
    );
