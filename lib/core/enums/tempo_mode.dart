enum TempoMode {
  fast('FAST'),
  slow('SLOW'),
  verySlow('VERY_SLOW');

  const TempoMode(this.label);

  final String label;

  static TempoMode fromName(String value) {
    return TempoMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => TempoMode.fast,
    );
  }
}
