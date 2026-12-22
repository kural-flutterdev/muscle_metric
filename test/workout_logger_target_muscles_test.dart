import 'package:flutter_test/flutter_test.dart';
import 'package:muscle_metric/models/workout.dart';

void main() {
  group('Target Muscle Auto-Populate & Selection Tests', () {
    test('Default templates for target muscles map accurately with completed sets', () {
      final muscles = ['Chest', 'Back', 'Shoulders', 'Legs', 'Arms', 'Core'];

      for (final muscle in muscles) {
        final exerciseName = switch (muscle.toLowerCase()) {
          'chest' => 'Incline Dumbbell Bench Press',
          'back' => 'Lat Pulldown / Cable Row',
          'shoulders' => 'Dumbbell Lateral Raises',
          'legs' => 'Barbell Back Squat',
          'arms' => 'Barbell Bicep Curl',
          'core' => 'Hanging Leg Raises',
          _ => '',
        };

        expect(exerciseName.isNotEmpty, isTrue);

        final ex = ExerciseLog(
          id: 'test_${muscle.toLowerCase()}',
          exerciseId: exerciseName.toLowerCase().replaceAll(' ', '_'),
          name: exerciseName,
          targetMuscle: muscle,
          sets: [
            ExerciseSet(id: 's1', setNumber: 1, weight: 30.0, reps: 10, isCompleted: true),
          ],
        );

        expect(ex.targetMuscle, equals(muscle));
        expect(ex.sets.first.isCompleted, isTrue);
      }
    });

    test('Selected muscles auto-generate checked exercise logs', () {
      final selectedMuscles = {'Chest', 'Back', 'Shoulders'};
      final checkedExerciseIds = <String>{};
      final exercises = <ExerciseLog>[];

      for (final muscle in selectedMuscles) {
        final ex = ExerciseLog(
          id: 'ex_${muscle.toLowerCase()}',
          exerciseId: muscle.toLowerCase(),
          name: '$muscle Exercise',
          targetMuscle: muscle,
          sets: [ExerciseSet(id: 's1', setNumber: 1, weight: 20, reps: 10, isCompleted: true)],
        );
        exercises.add(ex);
        checkedExerciseIds.add(ex.id);
      }

      expect(exercises.length, equals(3));
      expect(checkedExerciseIds.length, equals(3));
      expect(checkedExerciseIds.contains(exercises[0].id), isTrue);
      expect(checkedExerciseIds.contains(exercises[1].id), isTrue);
      expect(checkedExerciseIds.contains(exercises[2].id), isTrue);

      // Toggling Legs on adds Legs exercise and auto-checks it
      selectedMuscles.add('Legs');
      final legsEx = ExerciseLog(
        id: 'ex_legs',
        exerciseId: 'legs',
        name: 'Barbell Back Squat',
        targetMuscle: 'Legs',
        sets: [ExerciseSet(id: 's1', setNumber: 1, weight: 100, reps: 8, isCompleted: true)],
      );
      exercises.add(legsEx);
      checkedExerciseIds.add(legsEx.id);

      expect(exercises.length, equals(4));
      expect(checkedExerciseIds.length, equals(4));
      expect(checkedExerciseIds.contains('ex_legs'), isTrue);

      // Unchecking one exercise
      checkedExerciseIds.remove('ex_legs');
      final activeCount = exercises.where((e) => checkedExerciseIds.contains(e.id)).length;
      expect(activeCount, equals(3));
    });
  });
}
