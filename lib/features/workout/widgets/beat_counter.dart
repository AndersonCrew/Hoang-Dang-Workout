import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class BeatCounter extends StatelessWidget {
  const BeatCounter({
    required this.currentBeat,
    required this.totalBeats,
    required this.progress,
    required this.isPulsing,
    super.key,
  });

  final int currentBeat;
  final int totalBeats;
  final double progress;
  final bool isPulsing;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AspectRatio(
      aspectRatio: 1,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: progress.clamp(0, 1),
              strokeWidth: 12,
              strokeCap: StrokeCap.round,
              backgroundColor: colors.surfaceContainerHighest,
            ),
          ),
          Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.primary.withValues(alpha: 0.08),
                  border: Border.all(
                    color: colors.primary.withValues(alpha: 0.22),
                    width: 1.5,
                  ),
                ),
              )
              .animate(target: isPulsing ? 1 : 0)
              .scale(
                begin: const Offset(0.96, 0.96),
                end: const Offset(1.04, 1.04),
                duration: 220.ms,
                curve: Curves.easeOut,
              )
              .then()
              .scale(
                begin: const Offset(1.04, 1.04),
                end: const Offset(1, 1),
                duration: 280.ms,
                curve: Curves.easeOut,
              ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$currentBeat',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontSize: 96,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Nhịp $currentBeat / $totalBeats',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
