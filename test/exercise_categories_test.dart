import 'package:flutter_test/flutter_test.dart';
import 'package:muscle_metric/core/constants/app_constants.dart';
import 'package:muscle_metric/repositories/workout_repository.dart';

void main() {
  group('Target Muscle Workout Availability Tests', () {
    test('All target muscle groups have corresponding workout categories', () {
      final categories = AppConstants.defaultWorkoutCategories.map((c) => c.toLowerCase()).toSet();

      for (final muscle in AppConstants.muscleGroups) {
        final muscleLower = muscle.toLowerCase();
        // Either the muscle itself is a category, or it is mapped via a composite workout category (Push, Pull, Legs, Arms, etc.)
        final hasDirectOrMappedCategory = categories.contains(muscleLower) ||
            AppConstants.defaultWorkoutCategories.any((cat) {
              final mapped = AppConstants.getMusclesForCategory(cat);
              return mapped.any((m) => m.toLowerCase() == muscleLower);
            });

        expect(
          hasDirectOrMappedCategory,
          isTrue,
          reason: 'Target muscle $muscle should have an available workout category.',
        );
      }
    });

    test('All workout categories map to valid target muscles', () {
      for (final cat in AppConstants.defaultWorkoutCategories) {
        final muscles = AppConstants.getMusclesForCategory(cat);
        expect(muscles.isNotEmpty, isTrue, reason: 'Category $cat must map to at least one target muscle');
        for (final m in muscles) {
          expect(AppConstants.muscleGroups.contains(m), isTrue, reason: '$m should be in AppConstants.muscleGroups');
        }
      }
    });

    test('Comprehensive exercise library covers every target muscle group', () {
      final repo = WorkoutRepository();
      // getAllExerciseDefinitions falls back to _getDefaultExercises when box is uninitialized
      final exercises = repo.getAllExerciseDefinitions();

      for (final muscle in AppConstants.muscleGroups) {
        final matches = exercises.where((e) => e.muscleGroup.toLowerCase() == muscle.toLowerCase()).toList();
        expect(
          matches.isNotEmpty,
          isTrue,
          reason: 'Target muscle "$muscle" must have at least one exercise defined in the library',
        );
      }
    });
  });
}
