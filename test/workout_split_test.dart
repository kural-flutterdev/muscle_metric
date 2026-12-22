import 'package:flutter_test/flutter_test.dart';
import 'package:muscle_metric/models/workout_split.dart';
import 'package:muscle_metric/models/user_preferences.dart';

void main() {
  group('WorkoutSplit Model & Presets Tests', () {
    test('Verifies 3-Day, 4-Day, 5-Day, 6-Day, and 7-Day split templates', () {
      final threeDay = WorkoutSplitPresets.getTemplate(WorkoutSplitPresets.threeDay);
      expect(threeDay.length, 7);
      expect(threeDay[1], 'Full Body');
      expect(threeDay[2], 'Rest & Recovery');
      expect(threeDay[3], 'Full Body');
      expect(WorkoutSplitPresets.getDaysCount(WorkoutSplitPresets.threeDay), 3);

      final fourDay = WorkoutSplitPresets.getTemplate(WorkoutSplitPresets.fourDay);
      expect(fourDay.length, 7);
      expect(fourDay[1], 'Upper Body');
      expect(fourDay[3], 'Rest & Recovery');
      expect(WorkoutSplitPresets.getDaysCount(WorkoutSplitPresets.fourDay), 4);

      final fiveDay = WorkoutSplitPresets.getTemplate(WorkoutSplitPresets.fiveDay);
      expect(fiveDay.length, 7);
      expect(fiveDay[1], 'Chest');
      expect(fiveDay[2], 'Back');
      expect(fiveDay[4], 'Legs');
      expect(WorkoutSplitPresets.getDaysCount(WorkoutSplitPresets.fiveDay), 5);

      final sixDay = WorkoutSplitPresets.getTemplate(WorkoutSplitPresets.sixDay);
      expect(sixDay.length, 7);
      expect(sixDay[1], 'Push');
      expect(sixDay[2], 'Pull');
      expect(sixDay[3], 'Legs');
      expect(sixDay[7], 'Rest & Recovery');
      expect(WorkoutSplitPresets.getDaysCount(WorkoutSplitPresets.sixDay), 6);

      final sevenDay = WorkoutSplitPresets.getTemplate(WorkoutSplitPresets.sevenDay);
      expect(sevenDay.length, 7);
      expect(sevenDay[1], 'Chest');
      expect(sevenDay[2], 'Back');
      expect(sevenDay[3], 'Legs');
      expect(WorkoutSplitPresets.getDaysCount(WorkoutSplitPresets.sevenDay), 7);
    });

    test('UserPreferences correctly stores demographics and calculates age', () {
      final dob = DateTime(1995, 6, 15);
      final prefs = UserPreferences(
        name: 'Alex',
        gender: 'Male',
        dateOfBirth: dob,
      );

      expect(prefs.name, 'Alex');
      expect(prefs.gender, 'Male');
      expect(prefs.dateOfBirth, dob);
      expect(prefs.age, isNotNull);
      expect(prefs.age! >= 25, isTrue);

      final map = prefs.toMap();
      expect(map['gender'], 'Male');
      expect(map['dateOfBirth'], dob.toIso8601String());

      final restored = UserPreferences.fromMap(map);
      expect(restored.name, 'Alex');
      expect(restored.gender, 'Male');
      expect(restored.dateOfBirth, dob);
      expect(restored.age, prefs.age);
    });

    test('Verifies split info resolution and exercises', () {
      final chestInfo = WorkoutSplitPresets.getInfo('Chest');
      expect(chestInfo.name, 'Chest Day');
      expect(chestInfo.isRestDay, isFalse);
      expect(chestInfo.primaryMuscles.contains('Upper Chest'), isTrue);
      expect(chestInfo.recommendedExercises.contains('Barbell Bench Press'), isTrue);

      final backInfo = WorkoutSplitPresets.getInfo('Back');
      expect(backInfo.name, 'Back Day');
      expect(backInfo.isRestDay, isFalse);
      expect(backInfo.primaryMuscles.contains('Latissimus Dorsi'), isTrue);

      final restInfo = WorkoutSplitPresets.getInfo('Rest & Recovery');
      expect(restInfo.isRestDay, isTrue);
    });

    test('UserPreferences correctly stores and loads weekly split schedule', () {
      final prefs = UserPreferences(
        workoutSplitPreset: WorkoutSplitPresets.fourDay,
      );

      expect(prefs.workoutSplitPreset, WorkoutSplitPresets.fourDay);
      expect(prefs.weeklySplitSchedule[1], 'Upper Body');

      // Customize a day
      prefs.weeklySplitSchedule[3] = 'Chest';

      final map = prefs.toMap();
      expect(map['workoutSplitPreset'], WorkoutSplitPresets.fourDay);
      expect(map['weeklySplitSchedule']['3'], 'Chest');

      final restored = UserPreferences.fromMap(map);
      expect(restored.workoutSplitPreset, WorkoutSplitPresets.fourDay);
      expect(restored.weeklySplitSchedule[3], 'Chest');
      expect(restored.weeklySplitSchedule[1], 'Upper Body');
    });
  });
}
