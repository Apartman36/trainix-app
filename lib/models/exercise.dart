// Exercise domain model used by the generator, preview, timer, and storage.
import 'user_params.dart';

enum MuscleGroup { chest, back, legs, shoulders, arms, core, cardio, mobility }

enum ExerciseType { warmup, main, cooldown }

class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.description,
    required this.muscleGroup,
    required this.difficulty,
    required this.equipment,
    required this.type,
    required this.imageAsset,
    required this.isTimed,
    required this.defaultDuration,
    required this.highIntensity,
  });

  final String id;
  final String name;
  final String description;
  final MuscleGroup muscleGroup;
  final TrainingLevel difficulty;
  final EquipmentLevel equipment;
  final ExerciseType type;
  final String imageAsset;
  final bool isTimed;
  final int defaultDuration;
  final bool highIntensity;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'muscleGroup': muscleGroup.name,
      'difficulty': difficulty.name,
      'equipment': equipment.name,
      'type': type.name,
      'imageAsset': imageAsset,
      'isTimed': isTimed,
      'defaultDuration': defaultDuration,
      'highIntensity': highIntensity,
    };
  }

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      muscleGroup: _enumByName(
        MuscleGroup.values,
        json['muscleGroup'],
        MuscleGroup.core,
      ),
      difficulty: _enumByName(
        TrainingLevel.values,
        json['difficulty'],
        TrainingLevel.beginner,
      ),
      equipment: _enumByName(
        EquipmentLevel.values,
        json['equipment'],
        EquipmentLevel.none,
      ),
      type: _enumByName(ExerciseType.values, json['type'], ExerciseType.main),
      imageAsset: json['imageAsset'] as String,
      isTimed: json['isTimed'] as bool? ?? false,
      defaultDuration: json['defaultDuration'] as int? ?? 30,
      highIntensity: json['highIntensity'] as bool? ?? false,
    );
  }
}

T _enumByName<T extends Enum>(List<T> values, Object? name, T fallback) {
  for (final value in values) {
    if (value.name == name) {
      return value;
    }
  }
  return fallback;
}
