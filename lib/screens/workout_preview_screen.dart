// Shows a generated workout or read-only history workout details.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app.dart';
import '../models/exercise.dart';
import '../models/workout.dart';
import '../providers/settings_provider.dart';
import '../providers/workout_provider.dart';
import '../strings.dart';
import '../widgets/exercise_card.dart';
import '../widgets/primary_button.dart';

class WorkoutPreviewScreen extends StatefulWidget {
  const WorkoutPreviewScreen({
    this.readOnly = false,
    super.key,
  });

  final bool readOnly;

  @override
  State<WorkoutPreviewScreen> createState() => _WorkoutPreviewScreenState();
}

class _WorkoutPreviewScreenState extends State<WorkoutPreviewScreen> {
  bool _isGenerating = false;

  @override
  Widget build(BuildContext context) {
    final routeWorkout = ModalRoute.of(context)?.settings.arguments as Workout?;
    final providerWorkout = widget.readOnly
        ? null
        : context.watch<WorkoutProvider>().currentWorkout;
    final workout = widget.readOnly ? routeWorkout : providerWorkout;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.readOnly ? AppStrings.readOnlyWorkout : AppStrings.previewTitle),
      ),
      body: workout == null
          ? const _NoWorkoutView()
          : SafeArea(
              bottom: widget.readOnly,
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  8,
                  20,
                  widget.readOnly ? 24 : 140,
                ),
                children: [
                  Text(
                    workout.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${workout.exercises.length} ${AppStrings.exercisesCount} • ${workout.totalEstimatedMinutes} ${AppStrings.minutesShort}',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: const Color(0xFF667085),
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 18),
                  ..._buildSections(workout),
                ],
              ),
            ),
      bottomNavigationBar: workout == null || widget.readOnly
          ? null
          : _PreviewActions(
              isGenerating: _isGenerating,
              onStart: () => _startWorkout(workout),
              onRegenerate: _regenerateWorkout,
            ),
    );
  }

  List<Widget> _buildSections(Workout workout) {
    var visualIndex = 1;
    final widgets = <Widget>[];

    for (final type in ExerciseType.values) {
      final exercises = workout.exercises
          .where((item) => item.exercise.type == type)
          .toList(growable: false);
      if (exercises.isEmpty) {
        continue;
      }

      widgets
        ..add(_SectionTitle(title: _sectionTitle(type)))
        ..add(const SizedBox(height: 10));

      for (final exercise in exercises) {
        widgets
          ..add(ExerciseCard(workoutExercise: exercise, index: visualIndex))
          ..add(const SizedBox(height: 10));
        visualIndex += 1;
      }

      widgets.add(const SizedBox(height: 8));
    }

    return widgets;
  }

  String _sectionTitle(ExerciseType type) {
    return switch (type) {
      ExerciseType.warmup => AppStrings.warmupSection,
      ExerciseType.main => AppStrings.mainSection,
      ExerciseType.cooldown => AppStrings.cooldownSection,
    };
  }

  void _startWorkout(Workout workout) {
    context.read<WorkoutProvider>().startWorkout(workout);
    Navigator.of(context).pushReplacementNamed(AppRoutes.activeWorkout);
  }

  Future<void> _regenerateWorkout() async {
    setState(() => _isGenerating = true);
    final params = context.read<SettingsProvider>().params;
    await context.read<WorkoutProvider>().generateWorkout(params);
    if (mounted) {
      setState(() => _isGenerating = false);
    }
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
          ),
    );
  }
}

class _PreviewActions extends StatelessWidget {
  const _PreviewActions({
    required this.isGenerating,
    required this.onStart,
    required this.onRegenerate,
  });

  final bool isGenerating;
  final VoidCallback onStart;
  final VoidCallback onRegenerate;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PrimaryButton(
                label: AppStrings.startWorkout,
                icon: Icons.play_arrow,
                onPressed: isGenerating ? null : onStart,
              ),
              const SizedBox(height: 10),
              PrimaryButton(
                label: isGenerating
                    ? AppStrings.generatingWorkout
                    : AppStrings.regenerateWorkout,
                icon: Icons.refresh,
                isSecondary: true,
                onPressed: isGenerating ? null : onRegenerate,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoWorkoutView extends StatelessWidget {
  const _NoWorkoutView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.fitness_center, size: 48),
            const SizedBox(height: 16),
            Text(
              AppStrings.noWorkout,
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
    );
  }
}
