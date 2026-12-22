import 'package:flutter/material.dart';
import '../services/hive_service.dart';
import '../models/user_preferences.dart';
import '../models/workout_split.dart';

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
    loadPreferences();
    try {
      _hiveService.preferencesBox.watch().listen((_) {
        loadPreferences();
      });
    } catch (_) {}
  }

  void loadPreferences() {
    try {
      final map = _hiveService.preferencesBox.get('user_prefs');
      if (map != null && map is Map) {
        _preferences = UserPreferences.fromMap(map);
        notifyListeners();
        return;
      }
    } catch (_) {}
    _preferences = UserPreferences();
    notifyListeners();
  }

  Future<void> updateWorkoutSplitPreset(String preset) async {
    _preferences.workoutSplitPreset = preset;
    _preferences.weeklySplitSchedule = Map<int, String>.from(WorkoutSplitPresets.getTemplate(preset));

    final activeDays = _preferences.weeklySplitSchedule.values.where((s) => !s.toLowerCase().contains('rest')).length;
    if (activeDays > 0) {
      _preferences.weeklyWorkoutTarget = activeDays;
    }

    try {
      await _hiveService.preferencesBox.put('user_prefs', _preferences.toMap());
    } catch (_) {}
    notifyListeners();
  }

  Future<void> updateDaySplit(int weekday, String splitName) async {
    _preferences.weeklySplitSchedule[weekday] = splitName;
    _preferences.workoutSplitPreset = WorkoutSplitPresets.custom;

    final activeDays = _preferences.weeklySplitSchedule.values.where((s) => !s.toLowerCase().contains('rest')).length;
    if (activeDays > 0) {
      _preferences.weeklyWorkoutTarget = activeDays;
    }

    try {
      await _hiveService.preferencesBox.put('user_prefs', _preferences.toMap());
    } catch (_) {}
    notifyListeners();
  }

  Future<void> updateEntireSchedule(String preset, Map<int, String> schedule) async {
    _preferences.workoutSplitPreset = preset;
    _preferences.weeklySplitSchedule = Map<int, String>.from(schedule);

    final activeDays = schedule.values.where((s) => !s.toLowerCase().contains('rest')).length;
    if (activeDays > 0) {
      _preferences.weeklyWorkoutTarget = activeDays;
    }

    try {
      await _hiveService.preferencesBox.put('user_prefs', _preferences.toMap());
    } catch (_) {}
    notifyListeners();
  }

  Future<void> updatePreferences({
    String? name,
    String? gender,
    DateTime? dateOfBirth,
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
    String? workoutSplitPreset,
    Map<int, String>? weeklySplitSchedule,
    double? dailyWaterTarget,
    int? targetSessionDuration,
    int? targetSleepDurationMinutes,
    String? experienceLevel,
    List<String>? focusMuscles,
    bool? dailyMotivationEnabled,
    bool? photoReminderEnabled,
    bool? streakAlertEnabled,
    bool? oledPureBlack,
    int? accentColorIndex,
  }) async {
    if (name != null) _preferences.name = name;
    if (gender != null) _preferences.gender = gender;
    if (dateOfBirth != null) _preferences.dateOfBirth = dateOfBirth;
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
    if (workoutSplitPreset != null) _preferences.workoutSplitPreset = workoutSplitPreset;
    if (weeklySplitSchedule != null) _preferences.weeklySplitSchedule = weeklySplitSchedule;
    if (dailyWaterTarget != null) _preferences.dailyWaterTarget = dailyWaterTarget;
    if (targetSessionDuration != null) _preferences.targetSessionDuration = targetSessionDuration;
    if (targetSleepDurationMinutes != null) _preferences.targetSleepDurationMinutes = targetSleepDurationMinutes;
    if (experienceLevel != null) _preferences.experienceLevel = experienceLevel;
    if (focusMuscles != null) _preferences.focusMuscles = focusMuscles;
    if (dailyMotivationEnabled != null) _preferences.dailyMotivationEnabled = dailyMotivationEnabled;
    if (photoReminderEnabled != null) _preferences.photoReminderEnabled = photoReminderEnabled;
    if (streakAlertEnabled != null) _preferences.streakAlertEnabled = streakAlertEnabled;
    if (oledPureBlack != null) _preferences.oledPureBlack = oledPureBlack;
    if (accentColorIndex != null) _preferences.accentColorIndex = accentColorIndex;

    try {
      await _hiveService.preferencesBox.put('user_prefs', _preferences.toMap());
    } catch (_) {}
    notifyListeners();
  }
}
