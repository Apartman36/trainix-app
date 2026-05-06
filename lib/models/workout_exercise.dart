// Connects a source exercise with generated sets, reps or duration, and rest.
import 'exercise.dart';

class WorkoutExercise {
  const WorkoutExercise({
    required this.exercise,
    required this.sets,
    required this.restSeconds,
    this.reps,
    this.durationSeconds,
  });

  final Exercise exercise;
  final int sets;
  final int? reps;
  final int? durationSeconds;
  final int restSeconds;

  bool get isTimed => durationSeconds != null || exercise.isTimed;

  Map<String, dynamic> toJson() {
    return {
      'exercise': exercise.toJson(),
      'sets': sets,
      'reps': reps,
      'durationSeconds': durationSeconds,
      'restSeconds': restSeconds,
    };
  }

  factory WorkoutExercise.fromJson(Map<String, dynamic> json) {
    return WorkoutExercise(
      exercise: Exercise.fromJson(json['exercise'] as Map<String, dynamic>),
      sets: json['sets'] as int,
      reps: json['reps'] as int?,
      durationSeconds: json['durationSeconds'] as int?,
      restSeconds: json['restSeconds'] as int,
    );
  }
}
