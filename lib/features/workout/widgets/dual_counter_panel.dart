import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../viewmodels/workout_view_model.dart';

class DualCounterPanel extends StatelessWidget {
  const DualCounterPanel({
    required this.phase,
    required this.currentBeat,
    required this.totalBeats,
    required this.beatProgress,
    required this.restSeconds,
    required this.restProgress,
    required this.onBeatTap,
    super.key,
  });

  final WorkoutPhase phase;
  final int currentBeat;
  final int totalBeats;
  final double beatProgress;
  final int restSeconds;
  final double restProgress;
  final VoidCallback onBeatTap;

  @override
  Widget build(BuildContext context) {
    final isActiveBeat = phase == WorkoutPhase.activeSet;
    final isPreparing = phase == WorkoutPhase.preparing;
    final isActiveRest =
        phase == WorkoutPhase.resting ||
        phase == WorkoutPhase.restPaused ||
        phase == WorkoutPhase.finalCountdown;
    final isReady = phase == WorkoutPhase.ready;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 420;
        final gap = compact ? 12.0 : 16.0;
        final height = compact ? 190.0 : 260.0;

        return SizedBox(
          height: height,
          child: Row(
            children: [
              Expanded(
                child: _CounterRing(
                  title: isReady ? 'CHẠM ĐỂ TẬP' : 'NHỊP',
                  value: '$currentBeat',
                  subtitle: isPreparing
                      ? 'chuẩn bị'
                      : '$currentBeat / $totalBeats',
                  progress: beatProgress,
                  active: isActiveBeat || isPreparing,
                  enabled: true,
                  icon: Icons.touch_app,
                  primary: true,
                  onTap: onBeatTap,
                ),
              ),
              SizedBox(width: gap),
              Expanded(
                child: _CounterRing(
                  title: phase == WorkoutPhase.finalCountdown
                      ? 'CHUẨN BỊ'
                      : 'NGHỈ',
                  value: '$restSeconds',
                  subtitle: 'giây',
                  progress: restProgress,
                  active: isActiveRest,
                  enabled: false,
                  icon: Icons.hourglass_bottom,
                  primary: false,
                  onTap: null,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CounterRing extends StatelessWidget {
  const _CounterRing({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.progress,
    required this.active,
    required this.enabled,
    required this.icon,
    required this.primary,
    required this.onTap,
  });

  final String title;
  final String value;
  final String subtitle;
  final double progress;
  final bool active;
  final bool enabled;
  final IconData icon;
  final bool primary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final ringColor = active ? colors.primary : colors.secondary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: progress.clamp(0, 1),
                  strokeWidth: 10,
                  strokeCap: StrokeCap.round,
                  backgroundColor: colors.surfaceContainerHighest,
                  color: ringColor,
                ),
              ),
              Container(
                    width: primary ? 122 : 116,
                    height: primary ? 122 : 116,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ringColor.withValues(alpha: 0.08),
                      border: Border.all(
                        color: ringColor.withValues(alpha: 0.25),
                        width: 1.5,
                      ),
                    ),
                  )
                  .animate(target: active ? 1 : 0)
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
                    duration: 260.ms,
                  ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 22, color: ringColor),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value,
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontSize: primary ? 58 : 52,
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
