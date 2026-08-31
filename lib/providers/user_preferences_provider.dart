import 'package:flutter/material.dart';
import '../services/hive_service.dart';
import '../models/user_preferences.dart';

class UserPreferencesProvider extends ChangeNotifier {
  late UserPreferences _preferences;
  final HiveService _hiveService = HiveService();

  UserPreferences get preferences => _preferences;
  ThemeMode get themeMode {
    switch (_preferences.themeMode) {
      case 'light':
        return ThemeMode.light;
      case 'system':
        return ThemeMode.system;
      case 'dark':
      default:
        return ThemeMode.dark;
    }
  }

  UserPreferencesProvider() {
    _loadPreferences();
  }

  void _loadPreferences() {
    final map = _hiveService.preferencesBox.get('user_prefs');
    if (map != null && map is Map) {
      _preferences = UserPreferences.fromMap(map);
    } else {
      _preferences = UserPreferences();
    }
    notifyListeners();
  }

  Future<void> updatePreferences({
    String? name,
    String? weightUnit,
    String? lengthUnit,
    double? currentWeight,
    double? heightCm,
    String? mainGoal,
    int? weeklyWorkoutTarget,
    String? themeMode,
    bool? isOnboarded,
    bool? notificationsEnabled,
    bool? workoutReminder,
    bool? measurementReminder,
    bool? supplementReminder,
  }) async {
    if (name != null) _preferences.name = name;
    if (weightUnit != null) _preferences.weightUnit = weightUnit;
    if (lengthUnit != null) _preferences.lengthUnit = lengthUnit;
    if (currentWeight != null) _preferences.currentWeight = currentWeight;
    if (heightCm != null) _preferences.heightCm = heightCm;
    if (mainGoal != null) _preferences.mainGoal = mainGoal;
    if (weeklyWorkoutTarget != null) _preferences.weeklyWorkoutTarget = weeklyWorkoutTarget;
    if (themeMode != null) _preferences.themeMode = themeMode;
    if (isOnboarded != null) _preferences.isOnboarded = isOnboarded;
    if (notificationsEnabled != null) _preferences.notificationsEnabled = notificationsEnabled;
    if (workoutReminder != null) _preferences.workoutReminder = workoutReminder;
    if (measurementReminder != null) _preferences.measurementReminder = measurementReminder;
    if (supplementReminder != null) _preferences.supplementReminder = supplementReminder;

    await _hiveService.preferencesBox.put('user_prefs', _preferences.toMap());
    notifyListeners();
  }
}
