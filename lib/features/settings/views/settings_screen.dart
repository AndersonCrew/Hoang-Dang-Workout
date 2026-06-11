import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/settings_view_model.dart';
import '../widgets/settings_number_slider_tile.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SettingsViewModel>();
    final settings = vm.settings;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        children: [
          Text('Cài đặt', style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: 18),
          SettingsNumberSliderTile(
            title: 'Tempo nhanh',
            value: settings.fastTempoSeconds,
            suffix: 'giây',
            min: 1,
            max: 10,
            onChanged: vm.updateFastTempo,
          ),
          SettingsNumberSliderTile(
            title: 'Tempo chậm',
            value: settings.slowTempoSeconds,
            suffix: 'giây',
            min: 1,
            max: 12,
            onChanged: vm.updateSlowTempo,
          ),
          SettingsNumberSliderTile(
            title: 'Tempo rất chậm',
            value: settings.verySlowTempoSeconds,
            suffix: 'giây',
            min: 1,
            max: 20,
            onChanged: vm.updateVerySlowTempo,
          ),
          SettingsNumberSliderTile(
            title: 'Số nhịp mỗi hiệp',
            value: settings.beatsPerSet,
            suffix: 'nhịp',
            min: 1,
            max: 60,
            onChanged: vm.updateBeatsPerSet,
          ),
          SettingsNumberSliderTile(
            title: 'Số hiệp mục tiêu',
            value: settings.targetSets,
            suffix: 'hiệp',
            min: 1,
            max: 30,
            onChanged: vm.updateTargetSets,
          ),
          SettingsNumberSliderTile(
            title: 'Thời gian nghỉ mỗi hiệp',
            value: settings.restDurationSeconds,
            suffix: 'giây',
            min: 30,
            max: 300,
            onChanged: vm.updateRestDuration,
          ),
          const SizedBox(height: 6),
          Card(
            child: SwitchListTile(
              value: settings.soundEnabled,
              onChanged: vm.updateSoundEnabled,
              secondary: const Icon(Icons.volume_up),
              title: const Text('Âm thanh'),
            ),
          ),
          Card(
            child: SwitchListTile(
              value: settings.vibrationEnabled,
              onChanged: vm.updateVibrationEnabled,
              secondary: const Icon(Icons.vibration),
              title: const Text('Rung'),
            ),
          ),
        ],
      ),
    );
  }
}
