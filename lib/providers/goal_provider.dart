import 'package:flutter/material.dart';
import '../repositories/goal_repository.dart';
import '../models/fitness_goal.dart';

class GoalProvider extends ChangeNotifier {
  final GoalRepository _repository = GoalRepository();

  List<FitnessGoal> _goals = [];
  List<FitnessGoal> get goals => _goals;

  GoalProvider() {
    loadGoals();
  }

  void loadGoals() {
    _goals = _repository.getAllGoals();
    notifyListeners();
  }

  Future<void> saveGoal(FitnessGoal goal) async {
    await _repository.saveGoal(goal);
    loadGoals();
  }

  Future<void> deleteGoal(String id) async {
    await _repository.deleteGoal(id);
    loadGoals();
  }
}
