import '../models/workout.dart';
import '../models/body_measurement.dart';
import '../models/supplement_log.dart';
import '../models/fitness_goal.dart';
import '../models/personal_record.dart';

class AnalyticsService {
  /// Calculate current daily activity streak (workouts, measurements, or supplement logging)
  static int calculateActivityStreak({
    required List<Workout> workouts,
    required List<BodyMeasurement> measurements,
    required List<SupplementLog> supplementLogs,
  }) {
    final Set<String> activeDates = {};

    for (final w in workouts) {
      activeDates.add(_dateKey(w.date));
    }
    for (final m in measurements) {
      activeDates.add(_dateKey(m.date));
    }
    for (final s in supplementLogs) {
      if (s.status == 'taken') {
        activeDates.add(_dateKey(s.date));
      }
    }

    if (activeDates.isEmpty) return 0;

    int streak = 0;
    DateTime checkDate = DateTime.now();

    // Check today, if no entry today check starting yesterday
    if (!activeDates.contains(_dateKey(checkDate))) {
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    while (activeDates.contains(_dateKey(checkDate))) {
      streak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    return streak;
  }

  /// Weekly workout count for the current calendar week (Monday 00:00:00 to Sunday 23:59:59)
  static int getWeeklyWorkoutCount(List<Workout> workouts) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final mondayStart = today.subtract(Duration(days: now.weekday - 1));
    final nextMonday = mondayStart.add(const Duration(days: 7));

    return workouts.where((w) {
      final d = w.date;
      return (d.isAtSameMomentAs(mondayStart) || d.isAfter(mondayStart)) && d.isBefore(nextMonday);
    }).length;
  }

  /// Weekly consistency percentage (actual workouts / target workouts)
  static double getWeeklyConsistencyPercentage(List<Workout> workouts, int targetWeeklyWorkouts) {
    if (targetWeeklyWorkouts <= 0) return 100.0;
    final count = getWeeklyWorkoutCount(workouts);
    return ((count / targetWeeklyWorkouts) * 100).clamp(0.0, 100.0);
  }

  /// Get muscle training distribution (volume and set counts)
  static Map<String, int> getMuscleSetDistribution(List<Workout> workouts) {
    final Map<String, int> dist = {};
    for (final w in workouts) {
      for (final ex in w.exercises) {
        dist[ex.targetMuscle] = (dist[ex.targetMuscle] ?? 0) + ex.totalSets;
      }
    }
    return dist;
  }

  /// Dynamic motivational messages generated from real stored user data
  static List<String> generateDynamicInsights({
    required List<Workout> workouts,
    required List<BodyMeasurement> measurements,
    required List<FitnessGoal> goals,
    required List<PersonalRecord> prs,
    required int weeklyTarget,
  }) {
    final List<String> insights = [];

    // Weekly workout insight (always updated in real-time)
    final weeklyCount = getWeeklyWorkoutCount(workouts);
    if (weeklyCount > 0) {
      if (weeklyTarget > 0 && weeklyCount >= weeklyTarget) {
        insights.add("You trained $weeklyCount time${weeklyCount > 1 ? 's' : ''} this week — weekly goal reached!");
      } else if (weeklyTarget > 0) {
        final remaining = weeklyTarget - weeklyCount;
        insights.add("You trained $weeklyCount time${weeklyCount > 1 ? 's' : ''} this week. $remaining to reach your goal!");
      } else {
        insights.add("You trained $weeklyCount time${weeklyCount > 1 ? 's' : ''} this week.");
      }
    } else {
      insights.add("No workouts logged this week yet. Ready to train?");
    }

    // Weight insight
    final weightMeasurements = measurements.where((m) => m.weight != null).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    if (weightMeasurements.length >= 2) {
      final first = weightMeasurements.first.weight!;
      final latest = weightMeasurements.last.weight!;
      final diff = latest - first;
      if (diff.abs() >= 0.1) {
        final direction = diff > 0 ? "gained" : "lost";
        insights.add("You've $direction ${diff.abs().toStringAsFixed(1)} kg since your first log.");
      }
    }

    // Goal insight
    if (goals.isNotEmpty) {
      final activeGoal = goals.firstWhere((g) => !g.isCompleted, orElse: () => goals.first);
      if (activeGoal.targetValue > 0) {
        final diff = (activeGoal.targetValue - activeGoal.currentValue).abs();
        insights.add("You're ${diff.toStringAsFixed(1)} ${activeGoal.unit} away from reaching '${activeGoal.title}'.");
      }
    }

    // Measurement growth insight (e.g., arms / waist)
    final bicepMeasurements = measurements.where((m) => m.rightBicep != null || m.leftBicep != null).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    if (bicepMeasurements.length >= 2) {
      final firstVal = (bicepMeasurements.first.rightBicep ?? bicepMeasurements.first.leftBicep)!;
      final lastVal = (bicepMeasurements.last.rightBicep ?? bicepMeasurements.last.leftBicep)!;
      final diff = lastVal - firstVal;
      if (diff > 0.2) {
        insights.add("Your arms increased by ${diff.toStringAsFixed(1)} cm over time.");
      }
    }

    final waistMeasurements = measurements.where((m) => m.waist != null).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    if (waistMeasurements.length >= 2) {
      final diff = waistMeasurements.last.waist! - waistMeasurements.first.waist!;
      if (diff < -0.3) {
        insights.add("Your waist decreased by ${diff.abs().toStringAsFixed(1)} cm.");
      }
    }

    // PR insight
    if (prs.isNotEmpty) {
      final latestPR = prs.last;
      insights.add("Latest PR: ${latestPR.exerciseName} - ${latestPR.value.toStringAsFixed(1)} kg!");
    }

    if (insights.isEmpty) {
      insights.add("Consistency beats intensity. Log your first workout to see insights!");
    }

    return insights;
  }

  static String _dateKey(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }
}
