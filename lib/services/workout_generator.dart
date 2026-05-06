// Алгоритм генерации персональной тренировки Trainix.
//
// На вход алгоритм получает параметры пользователя и список упражнений из
// последних трёх тренировок. Дальше он определяет объём тренировки по времени,
// фильтрует базу упражнений по уровню, оборудованию и самочувствию, исключает
// недавние упражнения, подбирает разминку, основной блок и заминку, балансирует
// мышечные группы и назначает подходы, повторы, длительность и отдых.
// Если после исключения истории упражнений стало слишком мало, алгоритм
// возвращает упражнения из истории как запасной вариант, чтобы приложение
// никогда не падало и всегда могло собрать тренировку.
import 'dart:math';

import '../data/exercise_database.dart';
import '../models/exercise.dart';
import '../models/user_params.dart';
import '../models/workout.dart';
import '../models/workout_exercise.dart';
import '../strings.dart';

class WorkoutGenerator {
  const WorkoutGenerator._();

  static Workout generate({
    required UserParams params,
    required Set<String> recentExerciseIds,
    Random? random,
  }) {
    final safeRandom = random ?? Random();

    // Шаг 1. Определяем объём тренировки по выбранному времени.
    final volume = _determineVolume(params.timeMinutes);

    // Шаг 2. Сначала фильтруем упражнения только по объективным ограничениям:
    // оборудованию, уровню сложности и самочувствию.
    final basePool = exerciseDatabase.where((exercise) {
      final equipmentMatches = exercise.equipment.rank <= params.equipment.rank;
      final levelMatches = exercise.difficulty.rank <= params.level.rank;
      final energyMatches = params.energy != EnergyLevel.tired ||
          (exercise.difficulty != TrainingLevel.pro && !exercise.highIntensity);

      return equipmentMatches && levelMatches && energyMatches;
    }).toList();

    // Шаг 2.1. Убираем упражнения из последних трёх тренировок, чтобы подбор
    // ощущался разнообразнее и пользователь не видел один и тот же набор.
    var filteredPool = basePool
        .where((exercise) => !recentExerciseIds.contains(exercise.id))
        .toList();

    // Шаг 2.2. Если из-за истории упражнений стало слишком мало, возвращаем
    // их в пул как запасной вариант. Это важный edge case: приложение не должно
    // падать, даже если пользователь часто генерирует короткие тренировки.
    if (!_hasEnoughExercises(filteredPool, volume)) {
      filteredPool = basePool;
    }

    // Шаг 3. Выбираем упражнения для разминки из уже отфильтрованного пула.
    final warmupExercises = _pickRandomExercises(
      pool: filteredPool,
      type: ExerciseType.warmup,
      count: volume.warmupCount,
      random: safeRandom,
    );

    // Шаг 4. Выбираем основной блок с балансировкой мышечных групп.
    final mainExercises = _pickBalancedMainExercises(
      pool: filteredPool,
      count: volume.mainCount,
      random: safeRandom,
    );

    // Шаг 5. Выбираем заминку из низкоинтенсивных упражнений на восстановление.
    final cooldownExercises = _pickRandomExercises(
      pool: filteredPool,
      type: ExerciseType.cooldown,
      count: volume.cooldownCount,
      random: safeRandom,
    );

    final orderedExercises = [
      ...warmupExercises,
      ...mainExercises,
      ...cooldownExercises,
    ];

    // Шаг 6 и 7. Назначаем нагрузку по цели и корректируем её по самочувствию.
    final generatedExercises = orderedExercises
        .map((exercise) => _buildWorkoutExercise(exercise, params))
        .toList();

    // Шаг 8. Возвращаем готовую тренировку в порядке: разминка, основа, заминка.
    return Workout(
      id: 'workout_${DateTime.now().millisecondsSinceEpoch}',
      title:
          '${AppStrings.workoutTitlePrefix} ${params.goal.titleNoun}${AppStrings.workoutTitleSeparator}${params.timeMinutes} ${AppStrings.minutesShort}',
      dateCreated: DateTime.now(),
      exercises: generatedExercises,
      totalEstimatedMinutes: params.timeMinutes,
    );
  }

  static _WorkoutVolume _determineVolume(int timeMinutes) {
    if (timeMinutes <= 20) {
      return const _WorkoutVolume(warmupCount: 1, mainCount: 3, cooldownCount: 1);
    }

    if (timeMinutes <= 40) {
      return const _WorkoutVolume(warmupCount: 2, mainCount: 5, cooldownCount: 2);
    }

    return const _WorkoutVolume(warmupCount: 3, mainCount: 8, cooldownCount: 2);
  }

  static bool _hasEnoughExercises(List<Exercise> pool, _WorkoutVolume volume) {
    final warmupCount = pool.where((exercise) => exercise.type == ExerciseType.warmup).length;
    final mainCount = pool.where((exercise) => exercise.type == ExerciseType.main).length;
    final cooldownCount = pool.where((exercise) => exercise.type == ExerciseType.cooldown).length;

    return warmupCount >= volume.warmupCount &&
        mainCount >= volume.mainCount &&
        cooldownCount >= volume.cooldownCount;
  }

  static List<Exercise> _pickRandomExercises({
    required List<Exercise> pool,
    required ExerciseType type,
    required int count,
    required Random random,
  }) {
    final candidates = pool.where((exercise) => exercise.type == type).toList();
    if (candidates.isEmpty) {
      final fallback = exerciseDatabase.where((exercise) => exercise.type == type).toList();
      return _pickFromCandidates(fallback, count, random);
    }
    return _pickFromCandidates(candidates, count, random);
  }

  static List<Exercise> _pickBalancedMainExercises({
    required List<Exercise> pool,
    required int count,
    required Random random,
  }) {
    final selected = <Exercise>[];
    final usedIds = <String>{};
    final targetGroups = _targetMuscleGroups(count);

    // Для каждого целевого слота ищем упражнение нужной мышечной группы.
    // Если группа временно недоступна, берём ближайшую подходящую замену,
    // но всё равно не ставим подряд две одинаковые мышечные группы.
    for (final group in targetGroups) {
      final previousGroup = selected.isEmpty ? null : selected.last.muscleGroup;
      var candidates = pool
          .where(
            (exercise) =>
                exercise.type == ExerciseType.main &&
                exercise.muscleGroup == group &&
                exercise.muscleGroup != previousGroup &&
                !usedIds.contains(exercise.id),
          )
          .toList();

      candidates = candidates.isNotEmpty
          ? candidates
          : pool
              .where(
                (exercise) =>
                    exercise.type == ExerciseType.main &&
                    exercise.muscleGroup != previousGroup &&
                    !usedIds.contains(exercise.id),
              )
              .toList();

      candidates = candidates.isNotEmpty
          ? candidates
          : pool
              .where(
                (exercise) =>
                    exercise.type == ExerciseType.main &&
                    exercise.muscleGroup != previousGroup,
              )
              .toList();

      if (candidates.isEmpty) {
        candidates = exerciseDatabase
            .where(
              (exercise) =>
                  exercise.type == ExerciseType.main &&
                  exercise.muscleGroup != previousGroup,
            )
            .toList();
      }

      final chosen = candidates[random.nextInt(candidates.length)];
      selected.add(chosen);
      usedIds.add(chosen.id);
    }

    return selected;
  }

  static List<MuscleGroup> _targetMuscleGroups(int count) {
    if (count <= 3) {
      return const [MuscleGroup.legs, MuscleGroup.chest, MuscleGroup.core];
    }

    if (count <= 5) {
      return const [
        MuscleGroup.chest,
        MuscleGroup.back,
        MuscleGroup.legs,
        MuscleGroup.shoulders,
        MuscleGroup.core,
      ];
    }

    return const [
      MuscleGroup.chest,
      MuscleGroup.back,
      MuscleGroup.legs,
      MuscleGroup.shoulders,
      MuscleGroup.arms,
      MuscleGroup.core,
      MuscleGroup.cardio,
      MuscleGroup.legs,
    ];
  }

  static List<Exercise> _pickFromCandidates(
    List<Exercise> candidates,
    int count,
    Random random,
  ) {
    final selected = <Exercise>[];
    final available = [...candidates];

    while (selected.length < count && available.isNotEmpty) {
      final index = random.nextInt(available.length);
      selected.add(available.removeAt(index));
    }

    // Если уникальных кандидатов не хватило, добираем с повторениями.
    while (selected.length < count && candidates.isNotEmpty) {
      selected.add(candidates[random.nextInt(candidates.length)]);
    }

    return selected;
  }

  static WorkoutExercise _buildWorkoutExercise(Exercise exercise, UserParams params) {
    final load = _goalLoad(params.goal);
    var reps = load.reps;
    var restSeconds = load.restSeconds;

    // Самочувствие снижает количество повторений и увеличивает отдых.
    switch (params.energy) {
      case EnergyLevel.energetic:
        break;
      case EnergyLevel.normal:
        reps = (reps * 0.9).round();
        restSeconds += 5;
      case EnergyLevel.tired:
        reps = (reps * 0.75).round();
        restSeconds += 15;
    }

    return WorkoutExercise(
      exercise: exercise,
      sets: load.sets,
      reps: exercise.isTimed ? null : max(1, reps),
      durationSeconds: exercise.isTimed ? load.timedSeconds : null,
      restSeconds: restSeconds,
    );
  }

  static _GoalLoad _goalLoad(WorkoutGoal goal) {
    return switch (goal) {
      WorkoutGoal.weightLoss => const _GoalLoad(
          sets: 3,
          reps: 15,
          timedSeconds: 30,
          restSeconds: 30,
        ),
      WorkoutGoal.mass => const _GoalLoad(
          sets: 4,
          reps: 10,
          timedSeconds: 40,
          restSeconds: 60,
        ),
      WorkoutGoal.tone => const _GoalLoad(
          sets: 3,
          reps: 12,
          timedSeconds: 35,
          restSeconds: 45,
        ),
    };
  }
}

class _WorkoutVolume {
  const _WorkoutVolume({
    required this.warmupCount,
    required this.mainCount,
    required this.cooldownCount,
  });

  final int warmupCount;
  final int mainCount;
  final int cooldownCount;
}

class _GoalLoad {
  const _GoalLoad({
    required this.sets,
    required this.reps,
    required this.timedSeconds,
    required this.restSeconds,
  });

  final int sets;
  final int reps;
  final int timedSeconds;
  final int restSeconds;
}
