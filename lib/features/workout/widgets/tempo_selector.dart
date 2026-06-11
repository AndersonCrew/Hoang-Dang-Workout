import 'package:flutter/material.dart';

import '../../../core/enums/tempo_mode.dart';

class TempoSelector extends StatelessWidget {
  const TempoSelector({
    required this.selectedMode,
    required this.onChanged,
    required this.enabled,
    super.key,
  });

  final TempoMode selectedMode;
  final ValueChanged<TempoMode> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<TempoMode>(
      segments: TempoMode.values
          .map(
            (mode) => ButtonSegment<TempoMode>(
              value: mode,
              label: Text(_labelFor(mode)),
            ),
          )
          .toList(),
      selected: {selectedMode},
      onSelectionChanged: enabled ? (values) => onChanged(values.first) : null,
      showSelectedIcon: false,
      style: ButtonStyle(
        visualDensity: VisualDensity.compact,
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  String _labelFor(TempoMode mode) {
    return switch (mode) {
      TempoMode.fast => 'Nhanh',
      TempoMode.slow => 'Chậm',
      TempoMode.verySlow => 'Siêu chậm',
    };
  }
}
