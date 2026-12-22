import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class WorkoutSplitInfo {
  final String key;
  final String name;
  final String subtitle;
  final String description;
  final List<String> primaryMuscles;
  final List<String> recommendedExercises;
  final Color accentColor;
  final IconData icon;
  final bool isRestDay;

  const WorkoutSplitInfo({
    required this.key,
    required this.name,
    required this.subtitle,
    required this.description,
    required this.primaryMuscles,
    required this.recommendedExercises,
    required this.accentColor,
    required this.icon,
    this.isRestDay = false,
  });
}

class WorkoutSplitPresets {
  static const String threeDay = '3-Day Split (Full Body & Core)';
  static const String fourDay = '4-Day Split (Upper / Lower / PPL)';
  static const String fiveDay = '5-Day Split (Bro Split / Targeted)';
  static const String sixDay = '6-Day Split (Push / Pull / Legs)';
  static const String sevenDay = '7-Day Split (Everyday Active & Hybrid)';
  static const String custom = 'Custom Split';

  static const List<String> allPresets = [
    threeDay,
    fourDay,
    fiveDay,
    sixDay,
    sevenDay,
    custom,
  ];

  static int getDaysCount(String preset) {
    switch (preset) {
      case threeDay:
        return 3;
      case fourDay:
        return 4;
      case sixDay:
        return 6;
      case sevenDay:
        return 7;
      case fiveDay:
      default:
        return 5;
    }
  }

  /// Standard Day 1 (Mon) through 7 (Sun) templates
  static Map<int, String> getTemplate(String preset) {
    switch (preset) {
      case threeDay:
        return {
          1: 'Full Body',
          2: 'Rest & Recovery',
          3: 'Full Body',
          4: 'Rest & Recovery',
          5: 'Full Body',
          6: 'Rest & Recovery',
          7: 'Rest & Recovery',
        };
      case fourDay:
        return {
          1: 'Upper Body',
          2: 'Lower Body',
          3: 'Rest & Recovery',
          4: 'Push',
          5: 'Pull',
          6: 'Rest & Recovery',
          7: 'Rest & Recovery',
        };
      case sixDay:
        return {
          1: 'Push',
          2: 'Pull',
          3: 'Legs',
          4: 'Push',
          5: 'Pull',
          6: 'Legs',
          7: 'Rest & Recovery',
        };
      case sevenDay:
        return {
          1: 'Chest',
          2: 'Back',
          3: 'Legs',
          4: 'Shoulders',
          5: 'Arms',
          6: 'Core & Cardio',
          7: 'Active Recovery & Mobility',
        };
      case fiveDay:
      default:
        return {
          1: 'Chest',
          2: 'Back',
          3: 'Shoulders',
          4: 'Legs',
          5: 'Arms',
          6: 'Rest & Recovery',
          7: 'Rest & Recovery',
        };
    }
  }

  static const List<String> availableSplits = [
    'Chest',
    'Back',
    'Legs',
    'Shoulders',
    'Arms',
    'Push',
    'Pull',
    'Upper Body',
    'Lower Body',
    'Full Body',
    'Core & Cardio',
    'Rest & Recovery',
    'Active Recovery & Mobility',
  ];

  static WorkoutSplitInfo getInfo(String? rawName) {
    final name = rawName ?? 'Chest';
    final lower = name.toLowerCase();

    if (lower.contains('chest')) {
      return const WorkoutSplitInfo(
        key: 'Chest',
        name: 'Chest Day',
        subtitle: 'Pectorals & Triceps Focus',
        description: 'Maximize bench press power, clavicular hypertrophy, and inner chest compression.',
        primaryMuscles: ['Upper Chest', 'Mid Chest', 'Triceps', 'Front Delts'],
        recommendedExercises: [
          'Barbell Bench Press',
          'Incline Dumbbell Press',
          'Dumbbell Chest Fly',
          'Chest Dips',
          'Cable Crossover',
          'Push-ups',
        ],
        accentColor: AppTheme.primaryNeon,
        icon: Icons.fitness_center_rounded,
      );
    } else if (lower.contains('back')) {
      return const WorkoutSplitInfo(
        key: 'Back',
        name: 'Back Day',
        subtitle: 'Lat Width & Thickness',
        description: 'Build broad V-taper lats, dense rhomboids, and erect spinal strength.',
        primaryMuscles: ['Latissimus Dorsi', 'Rhomboids', 'Trapezius', 'Biceps'],
        recommendedExercises: [
          'Barbell Deadlift',
          'Pull-ups',
          'Lat Pulldown',
          'Barbell Bent-Over Row',
          'Seated Cable Row',
          'One-Arm Dumbbell Row',
        ],
        accentColor: Color(0xFF14B8A6),
        icon: Icons.arrow_upward_rounded,
      );
    } else if (lower.contains('leg') || lower.contains('lower body')) {
      return const WorkoutSplitInfo(
        key: 'Legs',
        name: 'Leg Day',
        subtitle: 'Quads, Hamstrings & Calves',
        description: 'Heavy squats, explosive quad extension, hamstring curls, and calf raises.',
        primaryMuscles: ['Quadriceps', 'Hamstrings', 'Glutes', 'Calves'],
        recommendedExercises: [
          'Barbell Back Squat',
          'Leg Press',
          'Romanian Deadlift (RDL)',
          'Leg Extensions',
          'Lying Leg Curl',
          'Standing Calf Raise',
        ],
        accentColor: AppTheme.accentAmber,
        icon: Icons.directions_run_rounded,
      );
    } else if (lower.contains('shoulder')) {
      return const WorkoutSplitInfo(
        key: 'Shoulders',
        name: 'Shoulders Day',
        subtitle: '3D Delts & Traps Hypertrophy',
        description: 'Heavy overhead presses and lateral raises for sculpted boulder shoulders.',
        primaryMuscles: ['Lateral Deltoids', 'Anterior Delts', 'Rear Delts', 'Traps'],
        recommendedExercises: [
          'Overhead Barbell Press',
          'Dumbbell Shoulder Press',
          'Dumbbell Lateral Raise',
          'Face Pull',
          'Cable Lateral Raise',
          'Arnold Press',
        ],
        accentColor: Color(0xFFBB86FC),
        icon: Icons.shield_outlined,
      );
    } else if (lower.contains('arm')) {
      return const WorkoutSplitInfo(
        key: 'Arms',
        name: 'Arms Day',
        subtitle: 'Biceps & Triceps Super-Pump',
        description: 'Targeted arm hypertrophy focusing on peaked biceps and Horseshoe triceps.',
        primaryMuscles: ['Biceps Brachii', 'Triceps Brachii', 'Brachialis', 'Forearms'],
        recommendedExercises: [
          'Barbell Curl',
          'Dumbbell Hammer Curl',
          'Tricep Rope Pushdown',
          'Lying Triceps Extension (Skull Crushers)',
          'Preacher Curl',
          'Close-Grip Bench Press',
        ],
        accentColor: Color(0xFF2979FF),
        icon: Icons.sports_mma_rounded,
      );
    } else if (lower.contains('push')) {
      return const WorkoutSplitInfo(
        key: 'Push',
        name: 'Push Day',
        subtitle: 'Chest, Shoulders & Triceps',
        description: 'Compound pushing movements driving upper body pressing power.',
        primaryMuscles: ['Chest', 'Anterior Delts', 'Triceps', 'Serratus'],
        recommendedExercises: [
          'Barbell Bench Press',
          'Overhead Barbell Press',
          'Incline Dumbbell Press',
          'Dumbbell Lateral Raise',
          'Tricep Rope Pushdown',
          'Close-Grip Bench Press',
        ],
        accentColor: Color(0xFFFF5252),
        icon: Icons.compress_rounded,
      );
    } else if (lower.contains('pull')) {
      return const WorkoutSplitInfo(
        key: 'Pull',
        name: 'Pull Day',
        subtitle: 'Back, Biceps & Rear Delts',
        description: 'Full vertical and horizontal pulling patterns with peak contraction.',
        primaryMuscles: ['Lats', 'Upper Back', 'Biceps', 'Rear Delts'],
        recommendedExercises: [
          'Barbell Deadlift',
          'Pull-ups',
          'Barbell Bent-Over Row',
          'Face Pull',
          'Barbell Curl',
          'Dumbbell Hammer Curl',
        ],
        accentColor: Color(0xFF00B0FF),
        icon: Icons.expand_rounded,
      );
    } else if (lower.contains('upper body')) {
      return const WorkoutSplitInfo(
        key: 'Upper Body',
        name: 'Upper Body Day',
        subtitle: 'Chest, Back & Arms Compound',
        description: 'Balanced upper torso workout combining pressing and pulling movements.',
        primaryMuscles: ['Chest', 'Back', 'Shoulders', 'Arms'],
        recommendedExercises: [
          'Barbell Bench Press',
          'Barbell Bent-Over Row',
          'Overhead Barbell Press',
          'Lat Pulldown',
          'Dumbbell Bicep Curl',
          'Tricep Rope Pushdown',
        ],
        accentColor: Color(0xFFFF6D00),
        icon: Icons.accessibility_new_rounded,
      );
    } else if (lower.contains('core') || lower.contains('cardio')) {
      return const WorkoutSplitInfo(
        key: 'Core & Cardio',
        name: 'Core & Cardio Day',
        subtitle: 'Abs Conditioning & High Intensity',
        description: 'Cardiovascular endurance coupled with rotational and isometric core bracing.',
        primaryMuscles: ['Rectus Abdominis', 'Obliques', 'Transverse Abdominis', 'Cardio Stamina'],
        recommendedExercises: [
          'Hanging Leg Raise',
          'Plank Hold',
          'Russian Twists',
          'Treadmill Running',
          'Rowing Machine',
          'Jump Rope',
        ],
        accentColor: Color(0xFFFF4081),
        icon: Icons.speed_rounded,
      );
    } else if (lower.contains('full body')) {
      return const WorkoutSplitInfo(
        key: 'Full Body',
        name: 'Full Body Day',
        subtitle: 'Compound Total Body Synergy',
        description: 'Multi-joint compound lifts testing full-body muscular activation.',
        primaryMuscles: ['Chest', 'Back', 'Quads', 'Hamstrings', 'Shoulders', 'Core'],
        recommendedExercises: [
          'Barbell Back Squat',
          'Barbell Bench Press',
          'Barbell Bent-Over Row',
          'Overhead Barbell Press',
          'Romanian Deadlift (RDL)',
          'Plank Hold',
        ],
        accentColor: Color(0xFFE040FB),
        icon: Icons.offline_bolt_rounded,
      );
    } else {
      // Rest or Active Recovery
      return const WorkoutSplitInfo(
        key: 'Rest & Recovery',
        name: 'Rest & Recovery',
        subtitle: 'Hydration, Sleep & Fascial Release',
        description: 'Crucial for muscle fiber repair, glycogen replenishment, and CNS recovery.',
        primaryMuscles: ['Full Body Rest', 'Mobility', 'Flexibility'],
        recommendedExercises: [
          'Full-Body Foam Rolling',
          'Cat-Cow Spinal Stretch',
          'Kneeling Hip Flexor Stretch',
          'World\'s Greatest Stretch',
          'Shoulder Dislocates',
        ],
        accentColor: Color(0xFF64B5F6),
        icon: Icons.nightlight_round,
        isRestDay: true,
      );
    }
  }

  static String getDayName(int weekday) {
    switch (weekday) {
      case 1:
        return 'Monday';
      case 2:
        return 'Tuesday';
      case 3:
        return 'Wednesday';
      case 4:
        return 'Thursday';
      case 5:
        return 'Friday';
      case 6:
        return 'Saturday';
      case 7:
        return 'Sunday';
      default:
        return 'Day $weekday';
    }
  }

  static String getDayShort(int weekday) {
    switch (weekday) {
      case 1:
        return 'MON';
      case 2:
        return 'TUE';
      case 3:
        return 'WED';
      case 4:
        return 'THU';
      case 5:
        return 'FRI';
      case 6:
        return 'SAT';
      case 7:
        return 'SUN';
      default:
        return 'D$weekday';
    }
  }
}
