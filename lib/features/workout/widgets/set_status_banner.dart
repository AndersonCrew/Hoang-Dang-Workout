import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lottie/lottie.dart';

class SetStatusBanner extends StatelessWidget {
  const SetStatusBanner({
    required this.message,
    required this.visible,
    super.key,
  });

  final String message;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox(height: 72);
    final colors = Theme.of(context).colorScheme;

    return SizedBox(
      height: 72,
      child:
          Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Lottie.asset(
                    'assets/lottie/pulse_ring.json',
                    width: 54,
                    height: 54,
                    repeat: true,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    message,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: colors.primary,
                    ),
                  ),
                ],
              )
              .animate()
              .fadeIn(duration: 220.ms)
              .slideY(begin: 0.2, end: 0, curve: Curves.easeOut),
    );
  }
}
