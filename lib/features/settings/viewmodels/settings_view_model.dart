import 'package:flutter/foundation.dart';

import '../data/models/app_settings_model.dart';
import '../domain/repositories/settings_repository.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel(this._repository);

  final SettingsRepository _repository;

  AppSettingsModel _settings = AppSettingsModel.defaults();
  bool _isLoading = true;

  AppSettingsModel get settings => _settings;
  bool get isLoading => _isLoading;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    _settings = await _repository.getSettings();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateFastTempo(int value) =>
      _save(_settings.copyWith(fastTempoSeconds: value));
  Future<void> updateSlowTempo(int value) =>
      _save(_settings.copyWith(slowTempoSeconds: value));
  Future<void> updateVerySlowTempo(int value) =>
      _save(_settings.copyWith(verySlowTempoSeconds: value));
  Future<void> updateBeatsPerSet(int value) =>
      _save(_settings.copyWith(beatsPerSet: value));
  Future<void> updateTargetSets(int value) =>
      _save(_settings.copyWith(targetSets: value));
  Future<void> updateRestDuration(int value) =>
      _save(_settings.copyWith(restDurationSeconds: value.clamp(30, 300)));
  Future<void> updateSoundEnabled(bool value) =>
      _save(_settings.copyWith(soundEnabled: value));
  Future<void> updateVibrationEnabled(bool value) =>
      _save(_settings.copyWith(vibrationEnabled: value));

  Future<void> _save(AppSettingsModel settings) async {
    _settings = settings;
    notifyListeners();
    await _repository.saveSettings(settings);
  }
}
