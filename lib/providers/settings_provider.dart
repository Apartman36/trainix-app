// Stores current user settings selected on the home screen.
import 'package:flutter/foundation.dart';

import '../models/user_params.dart';

class SettingsProvider extends ChangeNotifier {
  UserParams _params = const UserParams.defaults();

  UserParams get params => _params;

  void updateGoal(WorkoutGoal goal) {
    _params = _params.copyWith(goal: goal);
    notifyListeners();
  }

  void updateLevel(TrainingLevel level) {
    _params = _params.copyWith(level: level);
    notifyListeners();
  }

  void updateTime(int timeMinutes) {
    _params = _params.copyWith(timeMinutes: timeMinutes);
    notifyListeners();
  }

  void updateEquipment(EquipmentLevel equipment) {
    _params = _params.copyWith(equipment: equipment);
    notifyListeners();
  }

  void updateEnergy(EnergyLevel energy) {
    _params = _params.copyWith(energy: energy);
    notifyListeners();
  }
}
