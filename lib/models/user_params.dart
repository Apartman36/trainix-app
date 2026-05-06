// Defines user-selected workout settings and enum helpers.
import '../strings.dart';

enum WorkoutGoal { weightLoss, mass, tone }

enum TrainingLevel { beginner, intermediate, pro }

enum EquipmentLevel { none, dumbbells, gym }

enum EnergyLevel { energetic, normal, tired }

class UserParams {
  const UserParams({
    required this.goal,
    required this.level,
    required this.timeMinutes,
    required this.equipment,
    required this.energy,
  });

  const UserParams.defaults()
      : goal = WorkoutGoal.tone,
        level = TrainingLevel.beginner,
        timeMinutes = 30,
        equipment = EquipmentLevel.none,
        energy = EnergyLevel.normal;

  final WorkoutGoal goal;
  final TrainingLevel level;
  final int timeMinutes;
  final EquipmentLevel equipment;
  final EnergyLevel energy;

  UserParams copyWith({
    WorkoutGoal? goal,
    TrainingLevel? level,
    int? timeMinutes,
    EquipmentLevel? equipment,
    EnergyLevel? energy,
  }) {
    return UserParams(
      goal: goal ?? this.goal,
      level: level ?? this.level,
      timeMinutes: timeMinutes ?? this.timeMinutes,
      equipment: equipment ?? this.equipment,
      energy: energy ?? this.energy,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'goal': goal.name,
      'level': level.name,
      'timeMinutes': timeMinutes,
      'equipment': equipment.name,
      'energy': energy.name,
    };
  }

  factory UserParams.fromJson(Map<String, dynamic> json) {
    return UserParams(
      goal: _enumByName(WorkoutGoal.values, json['goal'], WorkoutGoal.tone),
      level: _enumByName(
        TrainingLevel.values,
        json['level'],
        TrainingLevel.beginner,
      ),
      timeMinutes: json['timeMinutes'] as int? ?? 30,
      equipment: _enumByName(
        EquipmentLevel.values,
        json['equipment'],
        EquipmentLevel.none,
      ),
      energy: _enumByName(EnergyLevel.values, json['energy'], EnergyLevel.normal),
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

extension WorkoutGoalText on WorkoutGoal {
  String get label {
    return switch (this) {
      WorkoutGoal.weightLoss => AppStrings.goalWeightLoss,
      WorkoutGoal.mass => AppStrings.goalMass,
      WorkoutGoal.tone => AppStrings.goalTone,
    };
  }

  String get titleNoun {
    return switch (this) {
      WorkoutGoal.weightLoss => AppStrings.goalWeightLossTitle,
      WorkoutGoal.mass => AppStrings.goalMassTitle,
      WorkoutGoal.tone => AppStrings.goalToneTitle,
    };
  }
}

extension TrainingLevelText on TrainingLevel {
  int get rank {
    return switch (this) {
      TrainingLevel.beginner => 0,
      TrainingLevel.intermediate => 1,
      TrainingLevel.pro => 2,
    };
  }

  String get label {
    return switch (this) {
      TrainingLevel.beginner => AppStrings.levelBeginner,
      TrainingLevel.intermediate => AppStrings.levelIntermediate,
      TrainingLevel.pro => AppStrings.levelPro,
    };
  }
}

extension EquipmentLevelText on EquipmentLevel {
  int get rank {
    return switch (this) {
      EquipmentLevel.none => 0,
      EquipmentLevel.dumbbells => 1,
      EquipmentLevel.gym => 2,
    };
  }

  String get label {
    return switch (this) {
      EquipmentLevel.none => AppStrings.equipmentNone,
      EquipmentLevel.dumbbells => AppStrings.equipmentDumbbells,
      EquipmentLevel.gym => AppStrings.equipmentGym,
    };
  }
}

extension EnergyLevelText on EnergyLevel {
  String get label {
    return switch (this) {
      EnergyLevel.energetic => AppStrings.energyEnergetic,
      EnergyLevel.normal => AppStrings.energyNormal,
      EnergyLevel.tired => AppStrings.energyTired,
    };
  }
}
