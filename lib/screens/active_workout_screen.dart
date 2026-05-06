// Full-screen active workout session with exercise and rest timers.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app.dart';
import '../models/workout_exercise.dart';
import '../providers/workout_provider.dart';
import '../strings.dart';
import '../widgets/placeholder_image.dart';
import '../widgets/primary_button.dart';
import '../widgets/timer_display.dart';

class ActiveWorkoutScreen extends StatefulWidget {
  const ActiveWorkoutScreen({super.key});

  @override
  State<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends State<ActiveWorkoutScreen> {
  Timer? _timer;
  bool _isFinishing = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        return;
      }
      final finished = context.read<WorkoutProvider>().tick();
      if (finished) {
        _finishWorkout();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WorkoutProvider>(
      builder: (context, provider, _) {
        final workout = provider.activeWorkout;
        final workoutExercise = provider.currentExercise;

        if (workout == null || workoutExercise == null) {
          return const _NoActiveWorkoutView();
        }

        final exercise = workoutExercise.exercise;
        final progress = (provider.exerciseIndex + 1) / workout.exercises.length;

        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ProgressHeader(
                    current: provider.exerciseIndex + 1,
                    total: workout.exercises.length,
                    progress: progress,
                  ),
                  const SizedBox(height: 16),
                  PlaceholderImage(
                    imageAsset: exercise.imageAsset,
                    muscleGroup: exercise.muscleGroup,
                    height: 220,
                    borderRadius: 18,
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    child: SingleChildScrollView(
                      child: _ExercisePanel(
                        isResting: provider.isResting,
                        isPaused: provider.isPaused,
                        remainingSeconds: provider.remainingSeconds,
                        currentSet: provider.currentSetNumber,
                        workoutExercise: workoutExercise,
                        onDone: () {
                          final finished = provider.completeCurrentSet();
                          if (finished) {
                            _finishWorkout();
                          }
                        },
                        onSkipRest: () {
                          final finished = provider.skipRest();
                          if (finished) {
                            _finishWorkout();
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _BottomControls(
                    isPaused: provider.isPaused,
                    onPauseToggle: provider.togglePause,
                    onNextExercise: () {
                      final finished = provider.skipToNextExercise();
                      if (finished) {
                        _finishWorkout();
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _finishWorkout() async {
    if (_isFinishing) {
      return;
    }
    _isFinishing = true;
    _timer?.cancel();

    await context.read<WorkoutProvider>().saveCompletedWorkout();
    if (!mounted) {
      return;
    }
    await Navigator.of(context).pushReplacementNamed(AppRoutes.workoutComplete);
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({
    required this.current,
    required this.total,
    required this.progress,
  });

  final int current;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${AppStrings.exerciseProgress} $current ${AppStrings.from} $total',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
              ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            minHeight: 8,
            value: progress,
            backgroundColor: Colors.black.withValues(alpha: 0.08),
          ),
        ),
      ],
    );
  }
}

class _ExercisePanel extends StatelessWidget {
  const _ExercisePanel({
    required this.isResting,
    required this.isPaused,
    required this.remainingSeconds,
    required this.currentSet,
    required this.workoutExercise,
    required this.onDone,
    required this.onSkipRest,
  });

  final bool isResting;
  final bool isPaused;
  final int remainingSeconds;
  final int currentSet;
  final WorkoutExercise workoutExercise;
  final VoidCallback onDone;
  final VoidCallback onSkipRest;

  @override
  Widget build(BuildContext context) {
    final exercise = workoutExercise.exercise;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isResting ? AppStrings.rest : exercise.name,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              isResting ? AppStrings.restHint : exercise.description,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: const Color(0xFF667085),
                    fontWeight: FontWeight.w500,
                  ),
            ),
            const SizedBox(height: 22),
            if (isResting) ...[
              TimerDisplay(seconds: remainingSeconds, isPaused: isPaused),
              const SizedBox(height: 16),
              PrimaryButton(
                label: AppStrings.skipRest,
                icon: Icons.skip_next,
                isSecondary: true,
                onPressed: onSkipRest,
              ),
            ] else if (workoutExercise.isTimed) ...[
              TimerDisplay(seconds: remainingSeconds, isPaused: isPaused),
              const SizedBox(height: 8),
              Text(
                '${AppStrings.currentSet} $currentSet ${AppStrings.from} ${workoutExercise.sets}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              const Text(
                AppStrings.timedExerciseHint,
                textAlign: TextAlign.center,
              ),
            ] else ...[
              Text(
                '${workoutExercise.sets} × ${workoutExercise.reps} ${AppStrings.repsLabel}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                '${AppStrings.currentSet} $currentSet ${AppStrings.from} ${workoutExercise.sets}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              const Text(
                AppStrings.repExerciseHint,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              PrimaryButton(
                label: AppStrings.done,
                icon: Icons.check,
                onPressed: onDone,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BottomControls extends StatelessWidget {
  const _BottomControls({
    required this.isPaused,
    required this.onPauseToggle,
    required this.onNextExercise,
  });

  final bool isPaused;
  final VoidCallback onPauseToggle;
  final VoidCallback onNextExercise;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: PrimaryButton(
            label: isPaused ? AppStrings.resume : AppStrings.pause,
            icon: isPaused ? Icons.play_arrow : Icons.pause,
            isSecondary: true,
            onPressed: onPauseToggle,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: PrimaryButton(
            label: AppStrings.nextExercise,
            icon: Icons.skip_next,
            onPressed: onNextExercise,
          ),
        ),
      ],
    );
  }
}

class _NoActiveWorkoutView extends StatelessWidget {
  const _NoActiveWorkoutView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.timer_off, size: 48),
              const SizedBox(height: 16),
              Text(
                AppStrings.noActiveWorkout,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const SizedBox(height: 18),
              PrimaryButton(
                label: AppStrings.backHome,
                onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.settings,
                  (route) => false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
