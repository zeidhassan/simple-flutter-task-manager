import 'package:hive/hive.dart';
import 'package:task_manager_app/core/constants/hive_boxes.dart';

class SettingsLocalDataSource {
  const SettingsLocalDataSource(this._box);

  final Box<dynamic> _box;

  Future<String?> readThemeMode() async {
    final value = _box.get(themeModeKey);
    return value is String ? value : null;
  }

  Future<void> writeThemeMode(String themeModeValue) {
    return _box.put(themeModeKey, themeModeValue);
  }
}
