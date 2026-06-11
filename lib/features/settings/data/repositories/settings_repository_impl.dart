import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_data_source.dart';
import '../models/app_settings_model.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._dataSource);

  final SettingsLocalDataSource _dataSource;

  @override
  Future<AppSettingsModel> getSettings() {
    return _dataSource.getSettings();
  }

  @override
  Future<void> saveSettings(AppSettingsModel settings) {
    return _dataSource.saveSettings(settings);
  }
}
