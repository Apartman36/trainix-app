// Configures providers, MaterialApp theme, and navigation routes.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/settings_provider.dart';
import 'providers/workout_provider.dart';
import 'screens/active_workout_screen.dart';
import 'screens/history_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/workout_complete_screen.dart';
import 'screens/workout_preview_screen.dart';
import 'strings.dart';
import 'theme.dart';

class AppRoutes {
  const AppRoutes._();

  static const settings = '/';
  static const history = '/history';
  static const workoutPreview = '/workout-preview';
  static const historyDetail = '/history-detail';
  static const activeWorkout = '/active-workout';
  static const workoutComplete = '/workout-complete';
}

class TrainixApp extends StatelessWidget {
  const TrainixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => WorkoutProvider()),
      ],
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: TrainixTheme.light,
        initialRoute: AppRoutes.settings,
        routes: {
          AppRoutes.settings: (_) => const SettingsScreen(),
          AppRoutes.history: (_) => const HistoryScreen(),
          AppRoutes.workoutPreview: (_) => const WorkoutPreviewScreen(),
          AppRoutes.historyDetail: (_) => const WorkoutPreviewScreen(readOnly: true),
          AppRoutes.activeWorkout: (_) => const ActiveWorkoutScreen(),
          AppRoutes.workoutComplete: (_) => const WorkoutCompleteScreen(),
        },
      ),
    );
  }
}
