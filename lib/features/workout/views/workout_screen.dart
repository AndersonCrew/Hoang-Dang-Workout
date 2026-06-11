import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../viewmodels/workout_view_model.dart';
import '../widgets/beat_count_input.dart';
import '../widgets/tempo_selector.dart';

class WorkoutScreen extends StatelessWidget {
  const WorkoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<WorkoutViewModel>();
    final isPreparing = vm.phase == WorkoutPhase.preparing;
    final isResting =
        vm.phase == WorkoutPhase.resting ||
        vm.phase == WorkoutPhase.restPaused ||
        vm.phase == WorkoutPhase.finalCountdown;
    final isCounting =
        vm.phase == WorkoutPhase.activeSet ||
        vm.phase == WorkoutPhase.pausedSet ||
        vm.phase == WorkoutPhase.setComplete;

    Widget content;
    if (isResting) {
      content = _RestScreen(vm: vm);
    } else if (isCounting) {
      content = _CountingScreen(vm: vm);
    } else {
      content = _SetupScreen(vm: vm);
    }

    return SafeArea(
      child: Stack(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: content,
          ),
          _PreparationToast(visible: isPreparing, value: vm.prepCountdownValue),
        ],
      ).animate().fadeIn(duration: 220.ms),
    );
  }
}

class _SetupScreen extends StatelessWidget {
  const _SetupScreen({required this.vm});

  final WorkoutViewModel vm;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const ValueKey('setup'),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      children: [
        _Header(
          title: 'THIẾT LẬP',
          trailing: IconButton.outlined(
            onPressed: () => _showSettingsSheet(context, vm),
            icon: const Icon(Icons.settings),
          ),
        ),
        const SizedBox(height: 28),
        _SetupValueCard(
          icon: Icons.fitness_center,
          color: const Color(0xFFFF7A1A),
          label: 'Số lần mỗi hiệp',
          value: vm.settings.beatsPerSet,
          suffix: '',
          canDecrease: vm.canEditPlan && vm.settings.beatsPerSet > 1,
          canIncrease: vm.canEditPlan && vm.settings.beatsPerSet < 60,
          onDecrease: () => vm.updateBeatsPerSet(vm.settings.beatsPerSet - 1),
          onIncrease: () => vm.updateBeatsPerSet(vm.settings.beatsPerSet + 1),
        ),
        const SizedBox(height: 14),
        _SetupValueCard(
          icon: Icons.layers,
          color: const Color(0xFF209BFF),
          label: 'Số hiệp',
          value: vm.settings.targetSets,
          suffix: '',
          canDecrease: vm.canEditPlan && vm.settings.targetSets > 1,
          canIncrease: vm.canEditPlan && vm.settings.targetSets < 30,
          onDecrease: () => vm.updateTargetSets(vm.settings.targetSets - 1),
          onIncrease: () => vm.updateTargetSets(vm.settings.targetSets + 1),
        ),
        const SizedBox(height: 14),
        _SetupValueCard(
          icon: Icons.timer,
          color: const Color(0xFF7CE44F),
          label: 'Thời gian nghỉ',
          value: vm.settings.restDurationSeconds,
          suffix: 'giây',
          canDecrease: vm.canEditPlan && vm.settings.restDurationSeconds > 30,
          canIncrease: vm.canEditPlan && vm.settings.restDurationSeconds < 300,
          onDecrease: () =>
              vm.updateRestDuration(vm.settings.restDurationSeconds - 1),
          onIncrease: () =>
              vm.updateRestDuration(vm.settings.restDurationSeconds + 1),
        ),
        const SizedBox(height: 16),
        TempoSelector(
          selectedMode: vm.tempoMode,
          enabled: vm.canEditPlan,
          onChanged: vm.selectTempoMode,
        ),
        const SizedBox(height: 28),
        _PrimaryActionButton(
          onPressed: vm.startSet,
          icon: const Icon(Icons.play_arrow),
          label: 'BẮT ĐẦU',
        ),
        const SizedBox(height: 14),
        Text(
          'Bấm 1 lần, app tự chạy hết buổi tập',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _CountingScreen extends StatelessWidget {
  const _CountingScreen({required this.vm});

  final WorkoutViewModel vm;

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFFF7A1A);

    return LayoutBuilder(
      key: const ValueKey('counting'),
      builder: (context, constraints) {
        final ringSize = min(
          constraints.maxWidth - 40,
          constraints.maxHeight * 0.38,
        ).clamp(220.0, 270.0);

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Column(
            children: [
              _Header(
                title: 'ĐẾM TỰ ĐỘNG',
                trailing: _RoundControlButton(
                  icon: vm.phase == WorkoutPhase.activeSet
                      ? Icons.pause
                      : Icons.play_arrow,
                  onPressed: vm.phase == WorkoutPhase.activeSet
                      ? vm.pauseSet
                      : vm.resumeSet,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: ringSize,
                height: ringSize,
                child: _ProgressRing(
                  color: orange,
                  progress: vm.beatProgress,
                  center: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${vm.currentBeat}',
                        style: Theme.of(context).textTheme.displayLarge
                            ?.copyWith(fontSize: 84, color: Colors.white),
                      ),
                      Text(
                        'lần',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: orange,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Text.rich(
                    TextSpan(
                      text: 'Hiệp ',
                      children: [
                        TextSpan(
                          text: '${vm.completedSets + 1}',
                          style: const TextStyle(color: orange),
                        ),
                        TextSpan(text: ' / ${vm.targetSets}'),
                      ],
                    ),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _LinearBeatProgress(
                current: vm.currentBeat,
                total: vm.settings.beatsPerSet,
                color: orange,
              ),
              const SizedBox(height: 18),
              _WaveBars(color: orange),
              const Spacer(),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'App tự đếm, người tập làm theo',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Cứ theo nhịp và hoàn thành hiệp này',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _SecondaryActionButton(
                onPressed: vm.stopWorkout,
                icon: const Icon(Icons.stop),
                label: 'Dừng buổi tập',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RestScreen extends StatelessWidget {
  const _RestScreen({required this.vm});

  final WorkoutViewModel vm;

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF18B6FF);
    final nextSet = min(vm.completedSets + 1, vm.targetSets);

    return LayoutBuilder(
      key: const ValueKey('rest'),
      builder: (context, constraints) {
        final ringSize = min(
          constraints.maxWidth - 40,
          constraints.maxHeight * 0.40,
        ).clamp(230.0, 280.0);

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Column(
            children: [
              _Header(
                title: 'NGHỈ TỰ ĐỘNG',
                trailing: _RoundControlButton(
                  icon: vm.phase == WorkoutPhase.restPaused
                      ? Icons.play_arrow
                      : Icons.pause,
                  onPressed: vm.phase == WorkoutPhase.restPaused
                      ? vm.resumeRest
                      : vm.pauseRest,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: ringSize,
                height: ringSize,
                child: _ProgressRing(
                  color: blue,
                  progress: vm.restProgress,
                  segmented: true,
                  center: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _formatClock(vm.restRemainingSeconds),
                        style: Theme.of(context).textTheme.displayLarge
                            ?.copyWith(fontSize: 58, color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'còn lại',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: blue,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Text.rich(
                    TextSpan(
                      text: 'Chuẩn bị hiệp ',
                      children: [
                        TextSpan(
                          text: '$nextSet',
                          style: const TextStyle(color: blue),
                        ),
                        TextSpan(text: ' / ${vm.targetSets}'),
                      ],
                    ),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Hết giờ app tự vào hiệp tiếp theo',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Sau nghỉ, app tiếp tục đếm tự động',
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: blue),
              ),
              const Spacer(),
              _PrimaryActionButton(
                onPressed: vm.skipRest,
                icon: const Icon(Icons.skip_next),
                label: 'Bỏ qua nghỉ',
              ),
              const SizedBox(height: 8),
              _SecondaryActionButton(
                onPressed: vm.stopWorkout,
                icon: const Icon(Icons.stop),
                label: 'Dừng buổi tập',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          const SizedBox(width: 48),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(width: 48, child: Center(child: trailing)),
        ],
      ),
    );
  }
}

class _SetupValueCard extends StatelessWidget {
  const _SetupValueCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.suffix,
    required this.canDecrease,
    required this.canIncrease,
    required this.onDecrease,
    required this.onIncrease,
  });

  final IconData icon;
  final Color color;
  final String label;
  final int value;
  final String suffix;
  final bool canDecrease;
  final bool canIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Column(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: color.withValues(alpha: 0.16),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(height: 14),
                _RoundControlButton(
                  icon: Icons.remove,
                  color: Colors.white,
                  onPressed: canDecrease ? onDecrease : null,
                ),
              ],
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$value',
                        style: Theme.of(context).textTheme.displayLarge
                            ?.copyWith(fontSize: 58, color: Colors.white),
                      ),
                      if (suffix.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            suffix,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            _RoundControlButton(
              icon: Icons.add,
              color: color,
              onPressed: canIncrease ? onIncrease : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundControlButton extends StatelessWidget {
  const _RoundControlButton({
    required this.icon,
    required this.onPressed,
    this.color,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon),
      color: color ?? Colors.white,
      style: IconButton.styleFrom(
        fixedSize: const Size(50, 50),
        backgroundColor: Colors.white.withValues(alpha: 0.05),
        disabledBackgroundColor: Colors.white.withValues(alpha: 0.02),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.16)),
      ),
    );
  }
}

class _PrimaryActionButton extends StatelessWidget {
  const _PrimaryActionButton({
    required this.onPressed,
    required this.icon,
    required this.label,
  });

  final VoidCallback? onPressed;
  final Widget icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: icon,
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFFFF6B00),
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(
          0xFFFF6B00,
        ).withValues(alpha: 0.28),
        disabledForegroundColor: Colors.white.withValues(alpha: 0.45),
        minimumSize: const Size.fromHeight(64),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
      ),
    );
  }
}

class _SecondaryActionButton extends StatelessWidget {
  const _SecondaryActionButton({
    required this.onPressed,
    required this.icon,
    required this.label,
  });

  final VoidCallback? onPressed;
  final Widget icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: icon,
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(56),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.28)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({
    required this.color,
    required this.progress,
    required this.center,
    this.segmented = false,
  });

  final Color color;
  final double progress;
  final Widget center;
  final bool segmented;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(
        painter: _RingPainter(
          color: color,
          progress: progress.clamp(0, 1),
          segmented: segmented,
        ),
        child: Center(child: center),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.color,
    required this.progress,
    required this.segmented,
  });

  final Color color;
  final double progress;
  final bool segmented;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.shortestSide * 0.055;
    final rect =
        Offset(stroke, stroke) &
        Size(size.width - stroke * 2, size.height - stroke * 2);
    final background = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.08);
    final active = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color;

    canvas.drawArc(rect, -pi * 1.2, pi * 1.4, false, background);

    if (segmented) {
      const segments = 26;
      final activeSegments = (segments * progress).round();
      for (var i = 0; i < segments; i++) {
        final segmentStart = -pi / 2 + (2 * pi / segments) * i;
        final segmentSweep = (2 * pi / segments) * 0.68;
        canvas.drawArc(
          rect,
          segmentStart,
          segmentSweep,
          false,
          i < activeSegments ? active : background,
        );
      }
      return;
    }

    canvas.drawArc(rect, -pi * 1.2, pi * 1.4 * progress, false, active);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.segmented != segmented;
  }
}

class _LinearBeatProgress extends StatelessWidget {
  const _LinearBeatProgress({
    required this.current,
    required this.total,
    required this.color,
  });

  final int current;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final value = total == 0 ? 0.0 : (current / total).clamp(0.0, 1.0);
    return Column(
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '$current',
                style: TextStyle(color: color, fontWeight: FontWeight.w900),
              ),
              TextSpan(text: ' / $total'),
            ],
          ),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            minHeight: 10,
            value: value,
            color: color,
            backgroundColor: Colors.white.withValues(alpha: 0.08),
          ),
        ),
      ],
    );
  }
}

class _WaveBars extends StatelessWidget {
  const _WaveBars({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    const heights = [8, 11, 16, 28, 18, 12, 22, 44, 24, 14, 28, 18, 10];
    return SizedBox(
      height: 58,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          for (var i = 0; i < heights.length; i++)
            Container(
                  width: 7,
                  height: heights[i].toDouble(),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(99),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.35),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                )
                .animate(
                  onPlay: (controller) => controller.repeat(reverse: true),
                )
                .scaleY(
                  begin: 0.55,
                  end: 1.12,
                  delay: (i * 55).ms,
                  duration: 520.ms,
                  curve: Curves.easeInOut,
                ),
        ],
      ),
    );
  }
}

class _PreparationToast extends StatelessWidget {
  const _PreparationToast({required this.visible, required this.value});

  final bool visible;
  final int value;

  @override
  Widget build(BuildContext context) {
    if (!visible || value <= 0) return const SizedBox.shrink();

    final colors = Theme.of(context).colorScheme;
    final text = '$value';

    return Positioned.fill(
      child: IgnorePointer(
        child: Container(
          color: Colors.black.withValues(alpha: 0.48),
          alignment: Alignment.center,
          child:
              Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.surface.withValues(alpha: 0.96),
                      border: Border.all(
                        color: colors.primary.withValues(alpha: 0.75),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: colors.primary.withValues(alpha: 0.28),
                          blurRadius: 36,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        text,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.displayLarge
                            ?.copyWith(
                              fontSize: value > 0 ? 92 : 42,
                              color: colors.primary,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                    ),
                  )
                  .animate(key: ValueKey(text))
                  .fadeIn(duration: 120.ms)
                  .scale(
                    begin: const Offset(0.82, 0.82),
                    end: const Offset(1, 1),
                    duration: 180.ms,
                    curve: Curves.easeOutBack,
                  ),
        ),
      ),
    );
  }
}

void _showSettingsSheet(BuildContext context, WorkoutViewModel vm) {
  showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
    ),
    builder: (context) {
      return ChangeNotifierProvider<WorkoutViewModel>.value(
        value: vm,
        child: Consumer<WorkoutViewModel>(
          builder: (context, sheetVm, _) {
            return ListView(
              padding: EdgeInsets.fromLTRB(
                20,
                18,
                20,
                20 + MediaQuery.viewInsetsOf(context).bottom,
              ),
              shrinkWrap: true,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'CÀI ĐẶT',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TempoSelector(
                  selectedMode: sheetVm.tempoMode,
                  enabled: sheetVm.canEditPlan,
                  onChanged: sheetVm.selectTempoMode,
                ),
                const SizedBox(height: 12),
                BeatCountInput(
                  title: 'Số lần mỗi hiệp',
                  value: sheetVm.settings.beatsPerSet,
                  enabled: sheetVm.canEditPlan,
                  suffix: 'lần',
                  helperText: 'Mặc định 10',
                  icon: Icons.fitness_center,
                  min: 1,
                  max: 60,
                  onChanged: sheetVm.updateBeatsPerSet,
                ),
                const SizedBox(height: 10),
                BeatCountInput(
                  title: 'Số hiệp',
                  value: sheetVm.settings.targetSets,
                  enabled: sheetVm.canEditPlan,
                  suffix: 'hiệp',
                  helperText: 'Đủ số hiệp sẽ reset về 0',
                  icon: Icons.layers,
                  min: 1,
                  max: 30,
                  onChanged: sheetVm.updateTargetSets,
                ),
                const SizedBox(height: 10),
                BeatCountInput(
                  title: 'Thời gian nghỉ',
                  value: sheetVm.settings.restDurationSeconds,
                  enabled: sheetVm.canEditPlan,
                  suffix: 'giây',
                  helperText: 'Tối thiểu 30 giây',
                  icon: Icons.timer,
                  min: 30,
                  max: 300,
                  onChanged: sheetVm.updateRestDuration,
                ),
              ],
            );
          },
        ),
      );
    },
  );
}

String _formatClock(int totalSeconds) {
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
}
