import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../core/enums/tempo_mode.dart';
import '../../../core/services/haptic_service.dart';
import '../../../core/services/music_player_service.dart';
import '../../settings/data/models/app_settings_model.dart';
import '../../settings/domain/repositories/settings_repository.dart';

enum WorkoutPhase {
  idle,
  preparing,
  activeSet,
  pausedSet,
  setComplete,
  resting,
  restPaused,
  finalCountdown,
  ready,
  workoutComplete,
}

class WorkoutViewModel extends ChangeNotifier {
  WorkoutViewModel({
    required SettingsRepository settingsRepository,
    required HapticService hapticService,
    required MusicPlayerService musicPlayerService,
  }) : _settingsRepository = settingsRepository,
       _hapticService = hapticService,
       _musicPlayerService = musicPlayerService;

  final SettingsRepository _settingsRepository;
  final HapticService _hapticService;
  final MusicPlayerService _musicPlayerService;

  Timer? _beatTimer;
  Timer? _restTimer;
  Timer? _prepTimer;
  bool _isCompletingSet = false;
  bool _hasPlayedRestCountdownMusic = false;

  AppSettingsModel _settings = AppSettingsModel.defaults();
  TempoMode _tempoMode = TempoMode.fast;
  WorkoutPhase _phase = WorkoutPhase.idle;
  int _currentBeat = 0;
  int _completedSets = 0;
  int _restRemainingSeconds = 0;
  int _countdownValue = 3;
  int _prepCountdownValue = 0;

  AppSettingsModel get settings => _settings;
  TempoMode get tempoMode => _tempoMode;
  WorkoutPhase get phase => _phase;
  int get currentBeat => _currentBeat;
  int get completedSets => _completedSets;
  int get restRemainingSeconds => _restRemainingSeconds;
  int get countdownValue => _countdownValue;
  int get prepCountdownValue => _prepCountdownValue;
  int get targetSets => _settings.targetSets;
  int get beatsRemaining =>
      (_settings.beatsPerSet - _currentBeat).clamp(0, _settings.beatsPerSet);
  double get beatProgress => _settings.beatsPerSet == 0
      ? 0
      : min(_currentBeat, _settings.beatsPerSet) / _settings.beatsPerSet;
  double get restProgress {
    if (_settings.restDurationSeconds == 0) return 1;
    return 1 - (_restRemainingSeconds / _settings.restDurationSeconds);
  }

  bool get canStartSet =>
      _phase == WorkoutPhase.idle || _phase == WorkoutPhase.ready;
  bool get canEditPlan =>
      _phase == WorkoutPhase.idle ||
      _phase == WorkoutPhase.ready ||
      _phase == WorkoutPhase.workoutComplete;
  bool get isSetRunning => _phase == WorkoutPhase.activeSet;
  bool get isSetPaused => _phase == WorkoutPhase.pausedSet;
  bool get isResting =>
      _phase == WorkoutPhase.resting || _phase == WorkoutPhase.finalCountdown;
  bool get isRestPaused => _phase == WorkoutPhase.restPaused;

  Future<void> load() async {
    _settings = await _settingsRepository.getSettings();
    _restRemainingSeconds = _settings.restDurationSeconds;
    notifyListeners();
  }

  void selectTempoMode(TempoMode mode) {
    if (!canEditPlan) {
      return;
    }
    _tempoMode = mode;
    notifyListeners();
  }

  Future<void> updateBeatsPerSet(int value) async {
    if (!canEditPlan) return;
    final beats = value.clamp(1, 60);
    _settings = _settings.copyWith(beatsPerSet: beats);
    _currentBeat = 0;
    notifyListeners();
    await _settingsRepository.saveSettings(_settings);
  }

  Future<void> updateTargetSets(int value) async {
    if (!canEditPlan) return;
    final sets = value.clamp(1, 30);
    _settings = _settings.copyWith(targetSets: sets);
    _completedSets = _completedSets.clamp(0, sets);
    notifyListeners();
    await _settingsRepository.saveSettings(_settings);
  }

  Future<void> updateRestDuration(int value) async {
    if (!canEditPlan) return;
    final restSeconds = value.clamp(30, 300);
    _settings = _settings.copyWith(restDurationSeconds: restSeconds);
    _restRemainingSeconds = restSeconds;
    notifyListeners();
    await _settingsRepository.saveSettings(_settings);
  }

  void startSet() {
    if (!canStartSet) return;
    _startPreparationCountdown();
  }

  void _startPreparationCountdown() {
    _prepTimer?.cancel();
    _beatTimer?.cancel();
    _currentBeat = 0;
    _prepCountdownValue = 14;
    _isCompletingSet = false;
    _phase = WorkoutPhase.preparing;
    notifyListeners();
    unawaited(
      _musicPlayerService.playAsset(
        'lib/raw/nhac dem nguoc.mp3',
        enabled: true,
      ),
    );
    _prepTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _prepCountdownValue--;

      if (_prepCountdownValue > 0) {
        notifyListeners();
        return;
      }

      timer.cancel();
      _prepCountdownValue = 0;
      _beginActiveSet();
    });
  }

  void _beginActiveSet() {
    if (_phase != WorkoutPhase.preparing) return;
    _currentBeat = 0;
    _prepCountdownValue = 0;
    _phase = WorkoutPhase.activeSet;
    notifyListeners();
    _beatTimer = Timer.periodic(
      _settings.intervalFor(_tempoMode),
      (_) => _onBeat(),
    );
  }

  void pauseSet() {
    if (_phase != WorkoutPhase.activeSet) return;
    _beatTimer?.cancel();
    unawaited(_musicPlayerService.stop());
    _phase = WorkoutPhase.pausedSet;
    notifyListeners();
  }

  void resumeSet() {
    if (_phase != WorkoutPhase.pausedSet) return;
    _phase = WorkoutPhase.activeSet;
    notifyListeners();
    _beatTimer?.cancel();
    _beatTimer = Timer.periodic(
      _settings.intervalFor(_tempoMode),
      (_) => _onBeat(),
    );
  }

  void activateBeatCircle() {
    if (canStartSet) {
      startSet();
      return;
    }
    if (_phase == WorkoutPhase.pausedSet) {
      resumeSet();
    }
  }

  Future<void> stopWorkout() async {
    _prepTimer?.cancel();
    _beatTimer?.cancel();
    _restTimer?.cancel();
    unawaited(_musicPlayerService.stop());
    _resetWorkout();
  }

  void pauseRest() {
    if (_phase != WorkoutPhase.resting &&
        _phase != WorkoutPhase.finalCountdown) {
      return;
    }
    _restTimer?.cancel();
    unawaited(_musicPlayerService.stop());
    _phase = WorkoutPhase.restPaused;
    notifyListeners();
  }

  void resumeRest() {
    if (_phase != WorkoutPhase.restPaused) return;
    _phase = _restRemainingSeconds <= 3
        ? WorkoutPhase.finalCountdown
        : WorkoutPhase.resting;
    notifyListeners();
    _startRestTimer();
  }

  Future<void> skipRest() async {
    _restTimer?.cancel();
    await _completeRest();
  }

  Future<void> _onBeat() async {
    if (_phase != WorkoutPhase.activeSet || _isCompletingSet) return;

    if (_currentBeat >= _settings.beatsPerSet) {
      _beatTimer?.cancel();
      await _completeSet();
      return;
    }

    _currentBeat = min(_currentBeat + 1, _settings.beatsPerSet);
    final isFinalBeat = _currentBeat >= _settings.beatsPerSet;
    if (isFinalBeat) {
      _beatTimer?.cancel();
    }

    notifyListeners();
    unawaited(_playBeatNumberFeedback(_currentBeat));

    if (isFinalBeat) {
      await _completeSet();
    }
  }

  Future<void> _completeSet() async {
    if (_isCompletingSet) return;
    _isCompletingSet = true;
    unawaited(_musicPlayerService.stop());
    _phase = WorkoutPhase.setComplete;
    _completedSets++;
    notifyListeners();
    unawaited(_playSetCompleteFeedback());

    if (_completedSets >= _settings.targetSets) {
      _phase = WorkoutPhase.workoutComplete;
      notifyListeners();
      await Future<void>.delayed(const Duration(milliseconds: 900));
      _resetWorkout();
      return;
    }

    await Future<void>.delayed(const Duration(milliseconds: 450));
    _startRest();
  }

  void _startRest() {
    _isCompletingSet = false;
    _hasPlayedRestCountdownMusic = false;
    _restRemainingSeconds = _settings.restDurationSeconds;
    _countdownValue = 3;
    _phase = _restRemainingSeconds <= 3
        ? WorkoutPhase.finalCountdown
        : WorkoutPhase.resting;
    notifyListeners();
    _startRestTimer();
  }

  void _startRestTimer() {
    _restTimer?.cancel();
    _restTimer = Timer.periodic(const Duration(seconds: 1), (_) async {
      if (_restRemainingSeconds <= 0) {
        _restTimer?.cancel();
        await _completeRest();
        return;
      }

      _restRemainingSeconds--;

      if (_restRemainingSeconds == 14 && !_hasPlayedRestCountdownMusic) {
        _hasPlayedRestCountdownMusic = true;
        unawaited(_musicPlayerService.playAsset('lib/raw/nhac dem nguoc.mp3'));
      }

      if (_restRemainingSeconds <= 3 && _restRemainingSeconds > 0) {
        _phase = WorkoutPhase.finalCountdown;
        _countdownValue = _restRemainingSeconds;
        unawaited(_playCountdownHaptic());
      }

      notifyListeners();

      if (_restRemainingSeconds == 0) {
        _restTimer?.cancel();
        await _completeRest();
      }
    });
  }

  Future<void> _completeRest() async {
    _restRemainingSeconds = 0;
    notifyListeners();
    _beginNextSetAfterRest();
  }

  void _beginNextSetAfterRest() {
    _currentBeat = 0;
    _prepCountdownValue = 0;
    _isCompletingSet = false;
    _phase = WorkoutPhase.activeSet;
    notifyListeners();
    _beatTimer?.cancel();
    _beatTimer = Timer.periodic(
      _settings.intervalFor(_tempoMode),
      (_) => _onBeat(),
    );
  }

  Future<void> _playBeatNumberFeedback(int beat) async {
    if (beat >= 1 && beat <= 20) {
      await _musicPlayerService.playAsset(
        'lib/raw/count_${beat.toString().padLeft(2, '0')}.wav',
      );
    }
    await _hapticService.beat(enabled: true);
  }

  Future<void> _playSetCompleteFeedback() async {
    await _hapticService.ready(enabled: true);
  }

  Future<void> _playCountdownHaptic() async {
    await _hapticService.countdown(enabled: true);
  }

  void _resetWorkout() {
    _prepTimer?.cancel();
    unawaited(_musicPlayerService.stop());
    _isCompletingSet = false;
    _hasPlayedRestCountdownMusic = false;
    _phase = WorkoutPhase.idle;
    _currentBeat = 0;
    _completedSets = 0;
    _restRemainingSeconds = _settings.restDurationSeconds;
    _countdownValue = 3;
    _prepCountdownValue = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    _prepTimer?.cancel();
    _beatTimer?.cancel();
    _restTimer?.cancel();
    super.dispose();
  }
}
