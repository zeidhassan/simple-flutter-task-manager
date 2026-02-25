import 'package:flutter/material.dart';
import 'package:task_manager_app/app/theme/theme_mode_mapper.dart';
import 'package:task_manager_app/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:task_manager_app/features/settings/domain/entities/app_settings.dart';
import 'package:task_manager_app/features/settings/domain/repositories/settings_repository.dart';

class HiveSettingsRepository implements SettingsRepository {
  const HiveSettingsRepository(this._localDataSource);

  final SettingsLocalDataSource _localDataSource;

  @override
  Future<AppSettings> getSettings() async {
    final stored = await _localDataSource.readThemeMode();
    return AppSettings(themeMode: ThemeModeMapper.fromStorageValue(stored));
  }

  @override
  Future<void> saveThemeMode(ThemeMode themeMode) {
    final storageValue = ThemeModeMapper.toStorageValue(themeMode);
    return _localDataSource.writeThemeMode(storageValue);
  }
}
