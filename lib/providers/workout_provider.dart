// Coordinates generated workouts, active workout session state, and history.
import 'package:flutter/foundation.dart';

import '../models/user_params.dart';
import '../models/workout.dart';
import '../models/workout_exercise.dart';
import '../services/history_service.dart';
import '../services/workout_generator.dart';

class WorkoutProvider extends ChangeNotifier {
  final HistoryService _historyService = HistoryService();

  Workout? _currentWorkout;
  Workout? _activeWorkout;
  Workout? _completedWorkout;
  int _exerciseIndex = 0;
  int _completedSets = 0;
  int _remainingSeconds = 0;
  bool _isResting = false;
  bool _isPaused = false;
  bool _isSessionCompleted = false;
  bool _isCompletedWorkoutSaved = false;

  Workout? get currentWorkout => _currentWorkout;
  Workout? get activeWorkout => _activeWorkout;
  Workout? get completedWorkout => _completedWorkout;
  int get exerciseIndex => _exerciseIndex;
  int get completedSets => _completedSets;
  int get remainingSeconds => _remainingSeconds;
  bool get isResting => _isResting;
  bool get isPaused => _isPaused;
  bool get isSessionCompleted => _isSessionCompleted;

  WorkoutExercise? get currentExercise {
    final workout = _activeWorkout;
    if (workout == null || workout.exercises.isEmpty) {
      return null;
    }
    return workout.exercises[_exerciseIndex];
  }

  int get currentSetNumber => _completedSets + 1;

  Future<Workout> generateWorkout(UserParams params) async {
    final recentExerciseIds = await _historyService.getRecentExerciseIds();
    final workout = WorkoutGenerator.generate(
      params: params,
      recentExerciseIds: recentExerciseIds,
    );
    _currentWorkout = workout;
    notifyListeners();
    return workout;
  }

  void startWorkout(Workout workout) {
    _activeWorkout = workout;
    _currentWorkout = workout;
    _completedWorkout = null;
    _exerciseIndex = 0;
    _completedSets = 0;
    _isResting = false;
    _isPaused = false;
    _isSessionCompleted = false;
    _isCompletedWorkoutSaved = false;
    _resetExerciseTimer();
    notifyListeners();
  }

  void togglePause() {
    _isPaused = !_isPaused;
    notifyListeners();
  }

  bool tick() {
    if (_activeWorkout == null || _isPaused || _isSessionCompleted) {
      return _isSessionCompleted;
    }

    final exercise = currentExercise;
    if (exercise == null) {
      _isSessionCompleted = true;
      notifyListeners();
      return true;
    }

    if (!_isResting && !exercise.isTimed) {
      return false;
    }

    if (_remainingSeconds > 0) {
      _remainingSeconds -= 1;
    }

    if (_remainingSeconds <= 0) {
      if (_isResting) {
        _finishRest();
      } else {
        _completeSetInternal();
      }
    }

    notifyListeners();
    return _isSessionCompleted;
  }

  bool completeCurrentSet() {
    if (_activeWorkout == null || _isResting || _isSessionCompleted) {
      return _isSessionCompleted;
    }
    _completeSetInternal();
    notifyListeners();
    return _isSessionCompleted;
  }

  bool skipRest() {
    if (!_isResting || _activeWorkout == null) {
      return _isSessionCompleted;
    }
    _finishRest();
    notifyListeners();
    return _isSessionCompleted;
  }

  bool skipToNextExercise() {
    final workout = _activeWorkout;
    if (workout == null || _isSessionCompleted) {
      return _isSessionCompleted;
    }

    if (_exerciseIndex >= workout.exercises.length - 1) {
      _isSessionCompleted = true;
      notifyListeners();
      return true;
    }

    _exerciseIndex += 1;
    _completedSets = 0;
    _isResting = false;
    _resetExerciseTimer();
    notifyListeners();
    return false;
  }

  Future<void> saveCompletedWorkout() async {
    final workout = _activeWorkout;
    if (workout == null || _isCompletedWorkoutSaved) {
      return;
    }

    await _historyService.addWorkout(workout);
    _completedWorkout = workout;
    _isCompletedWorkoutSaved = true;
    _activeWorkout = null;
    notifyListeners();
  }

  void clearCompletedWorkout() {
    _completedWorkout = null;
    notifyListeners();
  }

  void _completeSetInternal() {
    final workout = _activeWorkout;
    final exercise = currentExercise;
    if (workout == null || exercise == null) {
      _isSessionCompleted = true;
      return;
    }

    _completedSets += 1;

    final isLastSet = _completedSets >= exercise.sets;
    final isLastExercise = _exerciseIndex >= workout.exercises.length - 1;
    if (isLastSet && isLastExercise) {
      _isSessionCompleted = true;
      return;
    }

    _isResting = true;
    _remainingSeconds = exercise.restSeconds;
  }

  void _finishRest() {
    final exercise = currentExercise;
    if (exercise == null) {
      _isSessionCompleted = true;
      return;
    }

    if (_completedSets >= exercise.sets) {
      _exerciseIndex += 1;
      _completedSets = 0;
    }

    if (_activeWorkout == null || _exerciseIndex >= _activeWorkout!.exercises.length) {
      _isSessionCompleted = true;
      return;
    }

    _isResting = false;
    _resetExerciseTimer();
  }

  void _resetExerciseTimer() {
    final exercise = currentExercise;
    _remainingSeconds = exercise?.durationSeconds ?? 0;
  }
}
