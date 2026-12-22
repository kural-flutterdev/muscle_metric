import 'workout_split.dart';

class UserPreferences {
  String name;
  String? gender; // 'Male', 'Female', 'Other'
  DateTime? dateOfBirth;
  String weightUnit; // 'kg' or 'lbs'
  String lengthUnit; // 'cm' or 'inches'
  double currentWeight;
  double heightCm;
  String mainGoal;
  int weeklyWorkoutTarget;
  String themeMode; // 'dark', 'light', 'system'
  bool isOnboarded;
  bool notificationsEnabled;
  bool workoutReminder;
  bool measurementReminder;
  bool supplementReminder;

  // Split and Weekly Routine
  String workoutSplitPreset;
  Map<int, String> weeklySplitSchedule; // 1 = Monday, 7 = Sunday

  // Stitch Kinetic Targets & Attributes
  double dailyWaterTarget; // Liters
  int targetSessionDuration; // Minutes
  int targetSleepDurationMinutes; // Minutes (e.g. 480 = 8h)
  String experienceLevel; // Beginner, Intermediate, Experienced
  List<String> focusMuscles;
  bool dailyMotivationEnabled;
  bool photoReminderEnabled;
  bool streakAlertEnabled;
  bool oledPureBlack;
  int accentColorIndex; // 0 = Kinetic Volt, 1 = Electric Cyan, 2 = Neon Violet, 3 = Solar Amber

  UserPreferences({
    this.name = 'Athlete',
    this.gender,
    this.dateOfBirth,
    this.weightUnit = 'kg',
    this.lengthUnit = 'cm',
    this.currentWeight = 75.0,
    this.heightCm = 175.0,
    this.mainGoal = 'Build Muscle',
    this.weeklyWorkoutTarget = 5,
    this.themeMode = 'dark',
    this.isOnboarded = false,
    this.notificationsEnabled = true,
    this.workoutReminder = true,
    this.measurementReminder = true,
    this.supplementReminder = true,
    this.workoutSplitPreset = WorkoutSplitPresets.fiveDay,
    Map<int, String>? weeklySplitSchedule,
    this.dailyWaterTarget = 3.0,
    this.targetSessionDuration = 60,
    this.targetSleepDurationMinutes = 480,
    this.experienceLevel = 'Intermediate',
    List<String>? focusMuscles,
    this.dailyMotivationEnabled = true,
    this.photoReminderEnabled = true,
    this.streakAlertEnabled = true,
    this.oledPureBlack = true,
    this.accentColorIndex = 0,
  })  : weeklySplitSchedule = weeklySplitSchedule ?? WorkoutSplitPresets.getTemplate(workoutSplitPreset),
        focusMuscles = focusMuscles ?? ['Chest', 'Back', 'Shoulders', 'Arms'];

  int? get age {
    if (dateOfBirth == null) return null;
    final now = DateTime.now();
    int age = now.year - dateOfBirth!.year;
    if (now.month < dateOfBirth!.month || (now.month == dateOfBirth!.month && now.day < dateOfBirth!.day)) {
      age--;
    }
    return age;
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'gender': gender,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'weightUnit': weightUnit,
      'lengthUnit': lengthUnit,
      'currentWeight': currentWeight,
      'heightCm': heightCm,
      'mainGoal': mainGoal,
      'weeklyWorkoutTarget': weeklyWorkoutTarget,
      'themeMode': themeMode,
      'isOnboarded': isOnboarded,
      'notificationsEnabled': notificationsEnabled,
      'workoutReminder': workoutReminder,
      'measurementReminder': measurementReminder,
      'supplementReminder': supplementReminder,
      'workoutSplitPreset': workoutSplitPreset,
      'weeklySplitSchedule': weeklySplitSchedule.map((key, value) => MapEntry(key.toString(), value)),
      'dailyWaterTarget': dailyWaterTarget,
      'targetSessionDuration': targetSessionDuration,
      'targetSleepDurationMinutes': targetSleepDurationMinutes,
      'experienceLevel': experienceLevel,
      'focusMuscles': focusMuscles,
      'dailyMotivationEnabled': dailyMotivationEnabled,
      'photoReminderEnabled': photoReminderEnabled,
      'streakAlertEnabled': streakAlertEnabled,
      'oledPureBlack': oledPureBlack,
      'accentColorIndex': accentColorIndex,
    };
  }

  factory UserPreferences.fromMap(Map<dynamic, dynamic> map) {
    final preset = map['workoutSplitPreset'] as String? ?? WorkoutSplitPresets.fiveDay;

    Map<int, String> schedule = {};
    if (map['weeklySplitSchedule'] is Map) {
      final rawSchedule = map['weeklySplitSchedule'] as Map;
      rawSchedule.forEach((k, v) {
        final dayIndex = int.tryParse(k.toString());
        if (dayIndex != null && v != null) {
          schedule[dayIndex] = v.toString();
        }
      });
    }

    if (schedule.isEmpty) {
      schedule = WorkoutSplitPresets.getTemplate(preset);
    }

    DateTime? dob;
    if (map['dateOfBirth'] != null) {
      dob = DateTime.tryParse(map['dateOfBirth'].toString());
    }

    List<String> muscles = ['Chest', 'Back', 'Shoulders', 'Arms'];
    if (map['focusMuscles'] is List) {
      muscles = (map['focusMuscles'] as List).map((e) => e.toString()).toList();
    }

    return UserPreferences(
      name: map['name'] ?? 'Athlete',
      gender: map['gender'] as String?,
      dateOfBirth: dob,
      weightUnit: map['weightUnit'] ?? 'kg',
      lengthUnit: map['lengthUnit'] ?? 'cm',
      currentWeight: (map['currentWeight'] as num?)?.toDouble() ?? 75.0,
      heightCm: (map['heightCm'] as num?)?.toDouble() ?? 175.0,
      mainGoal: map['mainGoal'] ?? 'Build Muscle',
      weeklyWorkoutTarget: (map['weeklyWorkoutTarget'] as num?)?.toInt() ?? 5,
      themeMode: map['themeMode'] ?? 'dark',
      isOnboarded: map['isOnboarded'] ?? false,
      notificationsEnabled: map['notificationsEnabled'] ?? true,
      workoutReminder: map['workoutReminder'] ?? true,
      measurementReminder: map['measurementReminder'] ?? true,
      supplementReminder: map['supplementReminder'] ?? true,
      workoutSplitPreset: preset,
      weeklySplitSchedule: schedule,
      dailyWaterTarget: (map['dailyWaterTarget'] as num?)?.toDouble() ?? 3.0,
      targetSessionDuration: (map['targetSessionDuration'] as num?)?.toInt() ?? 60,
      targetSleepDurationMinutes: (map['targetSleepDurationMinutes'] as num?)?.toInt() ?? 480,
      experienceLevel: map['experienceLevel'] ?? 'Intermediate',
      focusMuscles: muscles,
      dailyMotivationEnabled: map['dailyMotivationEnabled'] ?? true,
      photoReminderEnabled: map['photoReminderEnabled'] ?? true,
      streakAlertEnabled: map['streakAlertEnabled'] ?? true,
      oledPureBlack: map['oledPureBlack'] ?? true,
      accentColorIndex: (map['accentColorIndex'] as num?)?.toInt() ?? 0,
    );
  }
}
