import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager_app/features/settings/domain/repositories/settings_repository.dart';

class ThemeController extends StateNotifier<ThemeMode> {
  ThemeController(this._repository) : super(ThemeMode.system) {
    unawaited(loadThemeMode());
  }

  final SettingsRepository _repository;

  Future<void> loadThemeMode() async {
    final settings = await _repository.getSettings();
    state = settings.themeMode;
  }

  Future<void> toggleLightDark() async {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(next);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await _repository.saveThemeMode(mode);
  }
}
