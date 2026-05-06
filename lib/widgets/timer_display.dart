// Large formatted countdown display for exercise and rest timers.
import 'package:flutter/material.dart';

class TimerDisplay extends StatelessWidget {
  const TimerDisplay({
    required this.seconds,
    this.isPaused = false,
    super.key,
  });

  final int seconds;
  final bool isPaused;

  @override
  Widget build(BuildContext context) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    final formatted =
        '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';

    return Text(
      formatted,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.displayLarge?.copyWith(
            fontWeight: FontWeight.w900,
            color: isPaused
                ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.45)
                : Theme.of(context).colorScheme.primary,
          ),
    );
  }
}
