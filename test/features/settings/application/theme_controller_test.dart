import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager_app/features/settings/application/controllers/theme_controller.dart';
import 'package:task_manager_app/features/settings/domain/entities/app_settings.dart';
import 'package:task_manager_app/features/settings/domain/repositories/settings_repository.dart';

void main() {
  group('ThemeController', () {
    test('loads and toggles persisted theme mode', () async {
      final repository = _FakeSettingsRepository(ThemeMode.dark);
      final controller = ThemeController(repository);

      await controller.loadThemeMode();
      expect(controller.state, ThemeMode.dark);

      await controller.toggleLightDark();
      expect(controller.state, ThemeMode.light);
      expect(repository.savedModes, [ThemeMode.light]);
    });
  });
}

class _FakeSettingsRepository implements SettingsRepository {
  _FakeSettingsRepository(this._mode);

  ThemeMode _mode;
  final List<ThemeMode> savedModes = <ThemeMode>[];

  @override
  Future<AppSettings> getSettings() async {
    return AppSettings(themeMode: _mode);
  }

  @override
  Future<void> saveThemeMode(ThemeMode themeMode) async {
    _mode = themeMode;
    savedModes.add(themeMode);
  }
}
