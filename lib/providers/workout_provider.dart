import 'dart:async';
import 'package:flutter/material.dart';
import '../repositories/workout_repository.dart';
import '../services/hive_service.dart';
import '../models/workout.dart';
import '../models/exercise_definition.dart';
import '../models/personal_record.dart';

class WorkoutProvider extends ChangeNotifier {
  final WorkoutRepository _repository = WorkoutRepository();
  StreamSubscription? _workoutsBoxSubscription;

  List<Workout> _workouts = [];
  List<ExerciseDefinition> _exerciseLibrary = [];
  List<PersonalRecord> _prs = [];
  PersonalRecord? _newlyAchievedPR;

  List<Workout> get workouts => _workouts;
  List<ExerciseDefinition> get exerciseLibrary => _exerciseLibrary;
  List<PersonalRecord> get prs => _prs;
  PersonalRecord? get newlyAchievedPR => _newlyAchievedPR;

  WorkoutProvider() {
    loadData();
    _initBoxWatcher();
  }

  void _initBoxWatcher() {
    try {
      _workoutsBoxSubscription = HiveService().workoutsBox.watch().listen((_) {
        loadData();
      });
    } catch (_) {
      // Box may not be opened in test environment
    }
  }

  @override
  void dispose() {
    _workoutsBoxSubscription?.cancel();
    super.dispose();
  }

  void loadData() {
    _workouts = _repository.getAllWorkouts();
    _exerciseLibrary = _repository.getAllExerciseDefinitions();
    _prs = _repository.getAllPRs();
    notifyListeners();
  }

  ExerciseDefinition? getExercise(String nameOrId) {
    return _exerciseLibrary.firstWhere(
      (e) =>
          e.id.toLowerCase() == nameOrId.toLowerCase() ||
          e.name.toLowerCase().trim() == nameOrId.toLowerCase().trim(),
      orElse: () => ExerciseDefinition(
        id: '',
        name: nameOrId,
        muscleGroup: 'Other',
        equipment: 'Standard',
      ),
    );
  }

  Future<void> saveWorkout(Workout workout) async {
    final previousPRCount = _prs.length;
    await _repository.saveWorkout(workout);
    loadData();

    if (_prs.length > previousPRCount) {
      _newlyAchievedPR = _prs.first;
    }
  }

  void clearPRCelebration() {
    _newlyAchievedPR = null;
    notifyListeners();
  }

  Future<void> deleteWorkout(String id) async {
    await _repository.deleteWorkout(id);
    loadData();
  }

  Future<void> saveExerciseDefinition(ExerciseDefinition ex) async {
    await _repository.saveExerciseDefinition(ex);
    loadData();
  }

  List<Workout> filterWorkoutsByCategory(String category) {
    if (category == 'All') return _workouts;
    return _workouts.where((w) => w.category.toLowerCase() == category.toLowerCase()).toList();
  }
}
