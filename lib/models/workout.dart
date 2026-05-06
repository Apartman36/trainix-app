// Workout aggregate model stored in history and shown across screens.
import 'workout_exercise.dart';

class Workout {
  const Workout({
    required this.id,
    required this.title,
    required this.dateCreated,
    required this.exercises,
    required this.totalEstimatedMinutes,
  });

  final String id;
  final String title;
  final DateTime dateCreated;
  final List<WorkoutExercise> exercises;
  final int totalEstimatedMinutes;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'dateCreated': dateCreated.toIso8601String(),
      'exercises': exercises.map((exercise) => exercise.toJson()).toList(),
      'totalEstimatedMinutes': totalEstimatedMinutes,
    };
  }

  factory Workout.fromJson(Map<String, dynamic> json) {
    return Workout(
      id: json['id'] as String,
      title: json['title'] as String,
      dateCreated: DateTime.parse(json['dateCreated'] as String),
      exercises: (json['exercises'] as List<dynamic>)
          .map((exercise) => WorkoutExercise.fromJson(exercise as Map<String, dynamic>))
          .toList(),
      totalEstimatedMinutes: json['totalEstimatedMinutes'] as int,
    );
  }
}
