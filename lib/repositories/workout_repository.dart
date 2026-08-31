import '../services/hive_service.dart';
import '../models/workout.dart';
import '../models/exercise_definition.dart';
import '../models/personal_record.dart';

class WorkoutRepository {
  final HiveService _hiveService = HiveService();

  List<Workout> getAllWorkouts() {
    final Map<dynamic, dynamic> rawMap = _hiveService.workoutsBox.toMap();
    final List<Workout> list = [];
    rawMap.forEach((key, val) {
      if (val is Map) {
        list.add(Workout.fromMap(val));
      }
    });
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<void> saveWorkout(Workout workout) async {
    await _hiveService.workoutsBox.put(workout.id, workout.toMap());
    await _checkAndUpdatePRs(workout);
  }

  Future<void> deleteWorkout(String workoutId) async {
    await _hiveService.workoutsBox.delete(workoutId);
  }

  // Exercise definitions library
  List<ExerciseDefinition> getAllExerciseDefinitions() {
    final Map<dynamic, dynamic> rawMap = _hiveService.exercisesBox.toMap();
    final List<ExerciseDefinition> list = [];
    rawMap.forEach((key, val) {
      if (val is Map) {
        list.add(ExerciseDefinition.fromMap(val));
      }
    });
    if (list.isEmpty) {
      // Seed default exercise definitions if empty
      return _getDefaultExercises();
    }
    return list;
  }

  Future<void> saveExerciseDefinition(ExerciseDefinition ex) async {
    await _hiveService.exercisesBox.put(ex.id, ex.toMap());
  }

  // PRs logic
  List<PersonalRecord> getAllPRs() {
    final Map<dynamic, dynamic> rawMap = _hiveService.prsBox.toMap();
    final List<PersonalRecord> list = [];
    rawMap.forEach((key, val) {
      if (val is Map) {
        list.add(PersonalRecord.fromMap(val));
      }
    });
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<void> _checkAndUpdatePRs(Workout workout) async {
    final currentPRs = getAllPRs();
    for (final ex in workout.exercises) {
      for (final set in ex.sets) {
        if (set.weight > 0) {
          final String key = '${ex.name}_heaviest_weight';
          final existingPR = currentPRs.firstWhere(
            (pr) => pr.exerciseName.toLowerCase() == ex.name.toLowerCase() && pr.recordType == 'heaviest_weight',
            orElse: () => PersonalRecord(
              id: '',
              exerciseName: ex.name,
              recordType: 'heaviest_weight',
              value: 0.0,
              date: DateTime.now(),
            ),
          );

          if (set.weight > existingPR.value) {
            final newPR = PersonalRecord(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              exerciseName: ex.name,
              recordType: 'heaviest_weight',
              value: set.weight,
              secondaryValue: set.reps.toDouble(),
              date: workout.date,
              previousValue: existingPR.value,
              notes: '${set.reps} reps',
            );
            await _hiveService.prsBox.put(newPR.id, newPR.toMap());
          }
        }
      }
    }
  }

  List<ExerciseDefinition> _getDefaultExercises() {
    return [
      ExerciseDefinition(id: 'bench_press', name: 'Bench Press', muscleGroup: 'Chest', equipment: 'Barbell', instructions: 'Lie on bench, unrack barbell, lower to mid-chest, push up.'),
      ExerciseDefinition(id: 'incline_dumbbell_press', name: 'Incline Dumbbell Press', muscleGroup: 'Chest', equipment: 'Dumbbell', instructions: 'Set bench to 30 deg, press dumbbells overhead.'),
      ExerciseDefinition(id: 'pull_ups', name: 'Pull-ups', muscleGroup: 'Back', equipment: 'Bodyweight', instructions: 'Overhand grip, pull chest to bar.'),
      ExerciseDefinition(id: 'lat_pulldown', name: 'Lat Pulldown', muscleGroup: 'Back', equipment: 'Cable', instructions: 'Pull bar down to upper chest while squeezing lats.'),
      ExerciseDefinition(id: 'barbell_squat', name: 'Barbell Back Squat', muscleGroup: 'Quads', equipment: 'Barbell', instructions: 'Bar on upper back, squat down until thighs parallel.'),
      ExerciseDefinition(id: 'deadlift', name: 'Barbell Deadlift', muscleGroup: 'Back', equipment: 'Barbell', instructions: 'Hinge hips, keep flat back, pull bar up close to shins.'),
      ExerciseDefinition(id: 'overhead_press', name: 'Overhead Barbell Press', muscleGroup: 'Shoulders', equipment: 'Barbell', instructions: 'Press bar overhead lockout.'),
      ExerciseDefinition(id: 'bicep_curl', name: 'Dumbbell Bicep Curl', muscleGroup: 'Biceps', equipment: 'Dumbbell', instructions: 'Curl weight towards shoulders.'),
      ExerciseDefinition(id: 'tricep_rope_pushdown', name: 'Tricep Rope Pushdown', muscleGroup: 'Triceps', equipment: 'Cable', instructions: 'Extend elbows down fully.'),
    ];
  }
}
