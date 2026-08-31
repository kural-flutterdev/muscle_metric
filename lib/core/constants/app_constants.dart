class AppConstants {
  static const String appName = 'MuscleMetric';
  static const String appTagline = 'Your Personal Fitness OS';

  // Hive Box Names
  static const String boxPreferences = 'preferences_box';
  static const String boxWorkouts = 'workouts_box';
  static const String boxExercises = 'exercises_box';
  static const String boxPRs = 'prs_box';
  static const String boxMeasurements = 'measurements_box';
  static const String boxPhotos = 'photos_box';
  static const String boxSupplements = 'supplements_box';
  static const String boxSupplementLogs = 'supplement_logs_box';
  static const String boxGoals = 'goals_box';
  static const String boxJournal = 'journal_box';
  static const String boxImports = 'imports_box';
  static const String boxCategories = 'categories_box';

  // Categories
  static const List<String> defaultWorkoutCategories = [
    'Push',
    'Pull',
    'Legs',
    'Chest',
    'Back',
    'Shoulders',
    'Arms',
    'Abs',
    'Upper Body',
    'Lower Body',
    'Full Body',
    'Cardio',
  ];

  static const List<String> muscleGroups = [
    'Chest',
    'Back',
    'Shoulders',
    'Biceps',
    'Triceps',
    'Forearms',
    'Abs',
    'Quads',
    'Hamstrings',
    'Glutes',
    'Calves',
    'Cardio',
    'Mobility',
  ];

  static const List<String> equipmentList = [
    'Barbell',
    'Dumbbell',
    'Cable',
    'Machine',
    'Bodyweight',
    'Kettlebell',
    'Smith Machine',
    'Bands',
    'Other',
  ];

  static const List<String> poseCategories = [
    'Front',
    'Side',
    'Back',
    'Flexed',
    'Relaxed',
    'Custom',
  ];

  static const List<String> supplementCategories = [
    'Protein',
    'Amino Acids',
    'Vitamins & Minerals',
    'Pre-Workout',
    'Recovery',
    'Joint Support',
    'General Health',
    'Custom',
  ];

  static const List<String> servingUnits = [
    'scoop',
    'tablet',
    'capsule',
    'gram',
    'ml',
    'serving',
    'custom',
  ];

  static const List<String> journalTags = [
    'Energy',
    'Strength',
    'Motivation',
    'Recovery',
    'Sleep',
    'Injury',
    'Diet',
  ];

  static const List<String> fitnessGoals = [
    'Build Muscle',
    'Lose Weight',
    'Increase Strength',
    'Maintain Fitness',
    'Body Recomposition',
    'Custom',
  ];

  static const List<String> motivationalQuotes = [
    'Consistency beats intensity.',
    'Small daily improvements are the key to long term results.',
    'Your only competition is who you were yesterday.',
    'Discipline is choosing between what you want now and what you want most.',
    'Trust the process and stay dedicated.',
    'Every rep brings you closer to your ultimate physique.',
    'Strength comes from overcoming what you once thought was impossible.',
  ];
}
