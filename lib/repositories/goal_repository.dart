import '../services/hive_service.dart';
import '../models/fitness_goal.dart';

class GoalRepository {
  final HiveService _hiveService = HiveService();

  List<FitnessGoal> getAllGoals() {
    final Map<dynamic, dynamic> rawMap = _hiveService.goalsBox.toMap();
    final List<FitnessGoal> list = [];
    rawMap.forEach((key, val) {
      if (val is Map) {
        list.add(FitnessGoal.fromMap(val));
      }
    });
    return list;
  }

  Future<void> saveGoal(FitnessGoal goal) async {
    await _hiveService.goalsBox.put(goal.id, goal.toMap());
  }

  Future<void> deleteGoal(String id) async {
    await _hiveService.goalsBox.delete(id);
  }
}
