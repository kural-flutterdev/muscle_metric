class UserPreferences {
  String name;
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

  UserPreferences({
    this.name = 'Athlete',
    this.weightUnit = 'kg',
    this.lengthUnit = 'cm',
    this.currentWeight = 75.0,
    this.heightCm = 175.0,
    this.mainGoal = 'Build Muscle',
    this.weeklyWorkoutTarget = 4,
    this.themeMode = 'dark',
    this.isOnboarded = false,
    this.notificationsEnabled = true,
    this.workoutReminder = true,
    this.measurementReminder = true,
    this.supplementReminder = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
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
    };
  }

  factory UserPreferences.fromMap(Map<dynamic, dynamic> map) {
    return UserPreferences(
      name: map['name'] ?? 'Athlete',
      weightUnit: map['weightUnit'] ?? 'kg',
      lengthUnit: map['lengthUnit'] ?? 'cm',
      currentWeight: (map['currentWeight'] as num?)?.toDouble() ?? 75.0,
      heightCm: (map['heightCm'] as num?)?.toDouble() ?? 175.0,
      mainGoal: map['mainGoal'] ?? 'Build Muscle',
      weeklyWorkoutTarget: (map['weeklyWorkoutTarget'] as num?)?.toInt() ?? 4,
      themeMode: map['themeMode'] ?? 'dark',
      isOnboarded: map['isOnboarded'] ?? false,
      notificationsEnabled: map['notificationsEnabled'] ?? true,
      workoutReminder: map['workoutReminder'] ?? true,
      measurementReminder: map['measurementReminder'] ?? true,
      supplementReminder: map['supplementReminder'] ?? true,
    );
  }
}
