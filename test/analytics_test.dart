import 'package:flutter_test/flutter_test.dart';
import 'package:muscle_metric/core/utils/formatters.dart';
import 'package:muscle_metric/models/workout.dart';
import 'package:muscle_metric/services/analytics_service.dart';

void main() {
  group('Formatters Tests', () {
    test('Format weight and unit conversions', () {
      expect(Formatters.kgToLbs(100), closeTo(220.462, 0.01));
      expect(Formatters.lbsToKg(220.462), closeTo(100, 0.01));
      expect(Formatters.cmToInches(25.4), closeTo(10, 0.01));
      expect(Formatters.formatWeight(82.5, 'kg'), equals('82.5 kg'));
    });

    test('Format volume display', () {
      expect(Formatters.formatVolume(850, 'kg'), equals('850 kg'));
      expect(Formatters.formatVolume(12500, 'kg'), equals('12.5k kg'));
    });

    test('Format duration display', () {
      expect(Formatters.formatDuration(3600), equals('1h 0m'));
      expect(Formatters.formatDuration(150), equals('2m 30s'));
    });
  });

  group('AnalyticsService Tests', () {
    test('Calculate activity streak', () {
      final now = DateTime.now();
      final workouts = [
        Workout(
          id: 'w1',
          name: 'Push Day',
          date: now,
          startTime: now,
          endTime: now.add(const Duration(minutes: 45)),
          durationSeconds: 2700,
          category: 'Push',
          exercises: [],
        ),
      ];

      final streak = AnalyticsService.calculateActivityStreak(
        workouts: workouts,
        measurements: [],
        supplementLogs: [],
      );

      expect(streak, equals(1));
    });

    test('Calculate muscle set distribution', () {
      final now = DateTime.now();
      final workouts = [
        Workout(
          id: 'w1',
          name: 'Chest & Arms',
          date: now,
          startTime: now,
          endTime: now,
          durationSeconds: 3000,
          category: 'Push',
          exercises: [
            ExerciseLog(
              id: 'ex1',
              exerciseId: 'bench',
              name: 'Bench Press',
              targetMuscle: 'Chest',
              sets: [
                ExerciseSet(id: 's1', setNumber: 1, weight: 60, reps: 10),
                ExerciseSet(id: 's2', setNumber: 2, weight: 70, reps: 8),
              ],
            ),
          ],
        ),
      ];

      final dist = AnalyticsService.getMuscleSetDistribution(workouts);
      expect(dist['Chest'], equals(2));
    });

    test('Real-time weekly workout count accurately filters current calendar week', () {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final mondayThisWeek = today.subtract(Duration(days: now.weekday - 1));

      final currentWeekWorkouts = [
        Workout(
          id: 'w_mon',
          name: 'Monday Workout',
          date: mondayThisWeek.add(const Duration(hours: 9)),
          startTime: mondayThisWeek.add(const Duration(hours: 9)),
          endTime: mondayThisWeek.add(const Duration(hours: 10)),
          durationSeconds: 3600,
          category: 'Push',
          exercises: [],
        ),
        Workout(
          id: 'w_wed',
          name: 'Wednesday Workout',
          date: mondayThisWeek.add(const Duration(days: 2, hours: 18)),
          startTime: mondayThisWeek.add(const Duration(days: 2, hours: 18)),
          endTime: mondayThisWeek.add(const Duration(days: 2, hours: 19)),
          durationSeconds: 3600,
          category: 'Pull',
          exercises: [],
        ),
        Workout(
          id: 'w_fri',
          name: 'Friday Workout',
          date: mondayThisWeek.add(const Duration(days: 4, hours: 14)),
          startTime: mondayThisWeek.add(const Duration(days: 4, hours: 14)),
          endTime: mondayThisWeek.add(const Duration(days: 4, hours: 15)),
          durationSeconds: 3600,
          category: 'Legs',
          exercises: [],
        ),
        // Workout from last week (should not be counted in current week)
        Workout(
          id: 'w_last_week',
          name: 'Past Workout',
          date: mondayThisWeek.subtract(const Duration(days: 2)),
          startTime: mondayThisWeek.subtract(const Duration(days: 2)),
          endTime: mondayThisWeek.subtract(const Duration(days: 2)),
          durationSeconds: 3600,
          category: 'Push',
          exercises: [],
        ),
      ];

      expect(AnalyticsService.getWeeklyWorkoutCount(currentWeekWorkouts), equals(3));
    });

    test('generateDynamicInsights produces real-time weekly progress insights', () {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final mondayThisWeek = today.subtract(Duration(days: now.weekday - 1));

      final threeWorkouts = [
        Workout(
          id: 'w1',
          name: 'Push',
          date: mondayThisWeek.add(const Duration(hours: 10)),
          startTime: mondayThisWeek,
          endTime: mondayThisWeek,
          durationSeconds: 3000,
          category: 'Push',
          exercises: [],
        ),
        Workout(
          id: 'w2',
          name: 'Pull',
          date: mondayThisWeek.add(const Duration(days: 1, hours: 10)),
          startTime: mondayThisWeek,
          endTime: mondayThisWeek,
          durationSeconds: 3000,
          category: 'Pull',
          exercises: [],
        ),
        Workout(
          id: 'w3',
          name: 'Legs',
          date: mondayThisWeek.add(const Duration(days: 2, hours: 10)),
          startTime: mondayThisWeek,
          endTime: mondayThisWeek,
          durationSeconds: 3000,
          category: 'Legs',
          exercises: [],
        ),
      ];

      final insights = AnalyticsService.generateDynamicInsights(
        workouts: threeWorkouts,
        measurements: [],
        goals: [],
        prs: [],
        weeklyTarget: 0,
      );

      expect(insights.first, equals('You trained 3 times this week.'));

      final zeroInsights = AnalyticsService.generateDynamicInsights(
        workouts: [],
        measurements: [],
        goals: [],
        prs: [],
        weeklyTarget: 0,
      );

      expect(zeroInsights.first, contains('No workouts logged this week yet'));
    });
  });
}
