import 'package:flutter/material.dart';
import 'package:task_manager_app/features/settings/domain/entities/app_settings.dart';

abstract class SettingsRepository {
  Future<AppSettings> getSettings();

  Future<void> saveThemeMode(ThemeMode themeMode);
}
