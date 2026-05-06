// Home screen where the user selects all workout generation parameters.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app.dart';
import '../models/user_params.dart';
import '../providers/settings_provider.dart';
import '../providers/workout_provider.dart';
import '../strings.dart';
import '../widgets/option_button_group.dart';
import '../widgets/primary_button.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isGenerating = false;

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    final params = settingsProvider.params;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settingsTitle)),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            _SettingsCard(
              child: OptionButtonGroup<WorkoutGoal>(
                title: AppStrings.goalTitle,
                options: {
                  for (final goal in WorkoutGoal.values) goal: goal.label,
                },
                selectedValue: params.goal,
                onChanged: settingsProvider.updateGoal,
              ),
            ),
            const SizedBox(height: 14),
            _SettingsCard(
              child: OptionButtonGroup<TrainingLevel>(
                title: AppStrings.levelTitle,
                options: {
                  for (final level in TrainingLevel.values) level: level.label,
                },
                selectedValue: params.level,
                onChanged: settingsProvider.updateLevel,
              ),
            ),
            const SizedBox(height: 14),
            _SettingsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          AppStrings.timeTitle,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                      Text(
                        '${params.timeMinutes} ${AppStrings.minutesShort}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                    ],
                  ),
                  Slider(
                    value: params.timeMinutes.toDouble(),
                    min: 10,
                    max: 60,
                    divisions: 10,
                    label: '${params.timeMinutes} ${AppStrings.minutesShort}',
                    onChanged: (value) => settingsProvider.updateTime(value.round()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _SettingsCard(
              child: OptionButtonGroup<EquipmentLevel>(
                title: AppStrings.equipmentTitle,
                options: {
                  for (final equipment in EquipmentLevel.values)
                    equipment: equipment.label,
                },
                selectedValue: params.equipment,
                onChanged: settingsProvider.updateEquipment,
              ),
            ),
            const SizedBox(height: 14),
            _SettingsCard(
              child: OptionButtonGroup<EnergyLevel>(
                title: AppStrings.energyTitle,
                options: {
                  for (final energy in EnergyLevel.values) energy: energy.label,
                },
                selectedValue: params.energy,
                onChanged: settingsProvider.updateEnergy,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _SettingsBottomBar(
        isGenerating: _isGenerating,
        onGenerate: () => _generateWorkout(params),
      ),
    );
  }

  Future<void> _generateWorkout(UserParams params) async {
    setState(() => _isGenerating = true);
    await context.read<WorkoutProvider>().generateWorkout(params);
    if (!mounted) {
      return;
    }
    setState(() => _isGenerating = false);
    await Navigator.of(context).pushNamed(AppRoutes.workoutPreview);
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    );
  }
}

class _SettingsBottomBar extends StatelessWidget {
  const _SettingsBottomBar({
    required this.isGenerating,
    required this.onGenerate,
  });

  final bool isGenerating;
  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: PrimaryButton(
                label: isGenerating
                    ? AppStrings.generatingWorkout
                    : AppStrings.generateWorkout,
                icon: Icons.auto_awesome,
                onPressed: isGenerating ? null : onGenerate,
              ),
            ),
            BottomNavigationBar(
              currentIndex: 0,
              onTap: (index) {
                if (index == 1) {
                  Navigator.of(context).pushReplacementNamed(AppRoutes.history);
                }
              },
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.tune),
                  label: AppStrings.settingsNav,
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.history),
                  label: AppStrings.historyNav,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
