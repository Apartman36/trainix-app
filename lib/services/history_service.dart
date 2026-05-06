// Persists the last 20 completed workouts in SharedPreferences as JSON.
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/workout.dart';

class HistoryService {
  static const _historyKey = 'trainix_workout_history_v1';
  static const _maxItems = 20;

  Future<List<Workout>> getWorkouts() async {
    final prefs = await SharedPreferences.getInstance();
    final rawHistory = prefs.getString(_historyKey);
    if (rawHistory == null || rawHistory.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(rawHistory) as List<dynamic>;
      return decoded
          .map((item) => Workout.fromJson(item as Map<String, dynamic>))
          .toList();
    } on FormatException catch (error) {
      debugPrint('History JSON parse error: $error');
      return [];
    } on TypeError catch (error) {
      debugPrint('History JSON type error: $error');
      return [];
    }
  }

  Future<void> addWorkout(Workout workout) async {
    final prefs = await SharedPreferences.getInstance();
    final workouts = await getWorkouts();
    final updated = [workout, ...workouts].take(_maxItems).toList();
    final encoded = jsonEncode(updated.map((item) => item.toJson()).toList());
    await prefs.setString(_historyKey, encoded);
  }

  Future<Set<String>> getRecentExerciseIds({int workoutCount = 3}) async {
    final workouts = await getWorkouts();
    return workouts
        .take(workoutCount)
        .expand((workout) => workout.exercises)
        .map((workoutExercise) => workoutExercise.exercise.id)
        .toSet();
  }
}
