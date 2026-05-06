// Compact card for generated workout exercises.
import 'package:flutter/material.dart';

import '../models/workout_exercise.dart';
import '../strings.dart';
import 'placeholder_image.dart';

class ExerciseCard extends StatelessWidget {
  const ExerciseCard({
    required this.workoutExercise,
    this.index,
    super.key,
  });

  final WorkoutExercise workoutExercise;
  final int? index;

  @override
  Widget build(BuildContext context) {
    final exercise = workoutExercise.exercise;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 92,
              child: PlaceholderImage(
                imageAsset: exercise.imageAsset,
                muscleGroup: exercise.muscleGroup,
                height: 92,
                borderRadius: 12,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (index != null) ...[
                        Text(
                          '$index. ',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                      ],
                      Expanded(
                        child: Text(
                          exercise.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _loadText(workoutExercise),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    exercise.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF667085),
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _loadText(WorkoutExercise item) {
    final effort = item.isTimed
        ? '${item.sets} x ${item.durationSeconds} ${AppStrings.secondsLabel}'
        : '${item.sets} x ${item.reps} ${AppStrings.repsLabel}';
    return '$effort • ${AppStrings.restLabel} ${item.restSeconds} ${AppStrings.secondsLabel}';
  }
}
