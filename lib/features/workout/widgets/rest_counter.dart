import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class RestCounter extends StatelessWidget {
  const RestCounter({
    required this.seconds,
    required this.progress,
    required this.isFinalCountdown,
    super.key,
  });

  final int seconds;
  final double progress;
  final bool isFinalCountdown;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final display = isFinalCountdown && seconds > 0
        ? '$seconds'
        : seconds.toString();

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
              color: isFinalCountdown ? colors.tertiary : colors.primary,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                    display,
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: isFinalCountdown ? 118 : 104,
                      color: colors.onSurface,
                    ),
                  )
                  .animate(target: isFinalCountdown ? seconds.toDouble() : 0)
                  .scale(
                    begin: const Offset(0.9, 0.9),
                    end: const Offset(1.08, 1.08),
                    duration: 180.ms,
                    curve: Curves.easeOut,
                  )
                  .then()
                  .scale(
                    begin: const Offset(1.08, 1.08),
                    end: const Offset(1, 1),
                    duration: 220.ms,
                  ),
              Text(
                isFinalCountdown ? 'CHUẨN BỊ' : 'NGHỈ',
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
