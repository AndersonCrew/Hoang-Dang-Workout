import '../../../../core/enums/tempo_mode.dart';

class AppSettingsModel {
  const AppSettingsModel({
    required this.fastTempoSeconds,
    required this.slowTempoSeconds,
    required this.verySlowTempoSeconds,
    required this.beatsPerSet,
    required this.targetSets,
    required this.restDurationSeconds,
    required this.soundEnabled,
    required this.vibrationEnabled,
  });

  factory AppSettingsModel.defaults() {
    return const AppSettingsModel(
      fastTempoSeconds: 1,
      slowTempoSeconds: 2,
      verySlowTempoSeconds: 4,
      beatsPerSet: 10,
      targetSets: 3,
      restDurationSeconds: 30,
      soundEnabled: true,
      vibrationEnabled: true,
    );
  }

  factory AppSettingsModel.fromMap(Map<dynamic, dynamic> map) {
    return AppSettingsModel(
      fastTempoSeconds: map['fastTempoSeconds'] as int? ?? 1,
      slowTempoSeconds: map['slowTempoSeconds'] as int? ?? 2,
      verySlowTempoSeconds: map['verySlowTempoSeconds'] as int? ?? 4,
      beatsPerSet: map['beatsPerSet'] as int? ?? 10,
      targetSets: map['targetSets'] as int? ?? 3,
      restDurationSeconds: ((map['restDurationSeconds'] as int?) ?? 30).clamp(
        30,
        300,
      ),
      soundEnabled: map['soundEnabled'] as bool? ?? true,
      vibrationEnabled: map['vibrationEnabled'] as bool? ?? true,
    );
  }

  final int fastTempoSeconds;
  final int slowTempoSeconds;
  final int verySlowTempoSeconds;
  final int beatsPerSet;
  final int targetSets;
  final int restDurationSeconds;
  final bool soundEnabled;
  final bool vibrationEnabled;

  Duration intervalFor(TempoMode mode) {
    return switch (mode) {
      TempoMode.fast => const Duration(milliseconds: 1500),
      TempoMode.slow => const Duration(seconds: 3),
      TempoMode.verySlow => const Duration(seconds: 5),
    };
  }

  AppSettingsModel copyWith({
    int? fastTempoSeconds,
    int? slowTempoSeconds,
    int? verySlowTempoSeconds,
    int? beatsPerSet,
    int? targetSets,
    int? restDurationSeconds,
    bool? soundEnabled,
    bool? vibrationEnabled,
  }) {
    return AppSettingsModel(
      fastTempoSeconds: fastTempoSeconds ?? this.fastTempoSeconds,
      slowTempoSeconds: slowTempoSeconds ?? this.slowTempoSeconds,
      verySlowTempoSeconds: verySlowTempoSeconds ?? this.verySlowTempoSeconds,
      beatsPerSet: beatsPerSet ?? this.beatsPerSet,
      targetSets: targetSets ?? this.targetSets,
      restDurationSeconds: restDurationSeconds ?? this.restDurationSeconds,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fastTempoSeconds': fastTempoSeconds,
      'slowTempoSeconds': slowTempoSeconds,
      'verySlowTempoSeconds': verySlowTempoSeconds,
      'beatsPerSet': beatsPerSet,
      'targetSets': targetSets,
      'restDurationSeconds': restDurationSeconds,
      'soundEnabled': soundEnabled,
      'vibrationEnabled': vibrationEnabled,
    };
  }
}
