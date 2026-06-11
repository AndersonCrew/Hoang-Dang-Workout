import 'package:hive_ce/hive.dart';

import '../models/app_settings_model.dart';

class SettingsLocalDataSource {
  SettingsLocalDataSource(this._box);

  static const _settingsKey = 'app_settings';

  final Box<dynamic> _box;

  Future<AppSettingsModel> getSettings() async {
    final stored = _box.get(_settingsKey);
    if (stored is Map) {
      return AppSettingsModel.fromMap(stored);
    }
    final defaults = AppSettingsModel.defaults();
    await saveSettings(defaults);
    return defaults;
  }

  Future<void> saveSettings(AppSettingsModel settings) async {
    await _box.put(_settingsKey, settings.toMap());
  }
}
