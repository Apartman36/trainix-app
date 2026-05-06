// Exercise image widget with a gradient and icon fallback for missing assets.
import 'package:flutter/material.dart';

import '../models/exercise.dart';

class PlaceholderImage extends StatelessWidget {
  const PlaceholderImage({
    required this.imageAsset,
    required this.muscleGroup,
    this.height = 128,
    this.borderRadius = 14,
    super.key,
  });

  final String imageAsset;
  final MuscleGroup muscleGroup;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Image.asset(
          imageAsset,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _GradientFallback(muscleGroup: muscleGroup),
        ),
      ),
    );
  }
}

class _GradientFallback extends StatelessWidget {
  const _GradientFallback({required this.muscleGroup});

  final MuscleGroup muscleGroup;

  @override
  Widget build(BuildContext context) {
    final colors = _colorsForGroup(muscleGroup);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Center(
        child: Icon(
          _iconForGroup(muscleGroup),
          color: Colors.white,
          size: 44,
        ),
      ),
    );
  }

  List<Color> _colorsForGroup(MuscleGroup group) {
    return switch (group) {
      MuscleGroup.chest => const [Color(0xFF2D5BFF), Color(0xFF6E8BFF)],
      MuscleGroup.back => const [Color(0xFF00A6A6), Color(0xFF5AD8C7)],
      MuscleGroup.legs => const [Color(0xFFFF6B35), Color(0xFFFFB067)],
      MuscleGroup.shoulders => const [Color(0xFF7C3AED), Color(0xFFB18CFF)],
      MuscleGroup.arms => const [Color(0xFFEF476F), Color(0xFFFF8FAB)],
      MuscleGroup.core => const [Color(0xFF111827), Color(0xFF4B5563)],
      MuscleGroup.cardio => const [Color(0xFFE11D48), Color(0xFFFB7185)],
      MuscleGroup.mobility => const [Color(0xFF16A34A), Color(0xFF86EFAC)],
    };
  }

  IconData _iconForGroup(MuscleGroup group) {
    return switch (group) {
      MuscleGroup.chest => Icons.fitness_center,
      MuscleGroup.back => Icons.accessibility_new,
      MuscleGroup.legs => Icons.directions_run,
      MuscleGroup.shoulders => Icons.sports_martial_arts,
      MuscleGroup.arms => Icons.sports_gymnastics,
      MuscleGroup.core => Icons.self_improvement,
      MuscleGroup.cardio => Icons.favorite,
      MuscleGroup.mobility => Icons.spa,
    };
  }
}
