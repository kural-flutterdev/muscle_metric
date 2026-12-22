class AppConstants {
  static const String appName = 'MuscleMetric';
  static const String appTagline = 'Your Personal Fitness OS';
  static const String appIcon = 'assets/images/icon.png';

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
    'Biceps',
    'Triceps',
    'Forearms',
    'Abs',
    'Quads',
    'Hamstrings',
    'Glutes',
    'Calves',
    'Upper Body',
    'Lower Body',
    'Full Body',
    'Cardio',
    'HIIT',
    'Mobility',
  ];

  static List<String> getMusclesForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'push':
        return ['Chest', 'Shoulders', 'Triceps'];
      case 'pull':
        return ['Back', 'Biceps', 'Forearms'];
      case 'legs':
        return ['Quads', 'Hamstrings', 'Glutes', 'Calves'];
      case 'chest':
        return ['Chest'];
      case 'back':
        return ['Back'];
      case 'shoulders':
        return ['Shoulders'];
      case 'arms':
        return ['Biceps', 'Triceps', 'Forearms'];
      case 'biceps':
        return ['Biceps'];
      case 'triceps':
        return ['Triceps'];
      case 'forearms':
        return ['Forearms'];
      case 'abs':
        return ['Abs'];
      case 'quads':
        return ['Quads'];
      case 'hamstrings':
        return ['Hamstrings'];
      case 'glutes':
        return ['Glutes'];
      case 'calves':
        return ['Calves'];
      case 'upper body':
        return ['Chest', 'Back', 'Shoulders', 'Biceps', 'Triceps'];
      case 'lower body':
        return ['Quads', 'Hamstrings', 'Glutes', 'Calves'];
      case 'full body':
        return ['Chest', 'Back', 'Shoulders', 'Biceps', 'Triceps', 'Quads', 'Hamstrings', 'Glutes', 'Abs'];
      case 'cardio':
        return ['Cardio'];
      case 'hiit':
        return ['Cardio', 'Abs'];
      case 'mobility':
        return ['Mobility'];
      default:
        return muscleGroups;
    }
  }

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
    'Creatine & Strength',
    'Vitamins & Minerals',
    'Omega & Healthy Fats',
    'Amino Acids',
    'Pre-Workout',
    'Recovery',
    'Joint Support',
    'General Health',
    'Custom',
  ];

  static const List<String> servingUnits = [
    'scoop',
    'tablet',
    'tablets',
    'softgel',
    'capsule',
    'capsules',
    'g',
    'mg',
    'gram',
    'ml',
    'serving',
    'custom',
  ];

  static const List<String> scoopLevelOptions = [
    '0.5 Scoop (Half)',
    '1 Level Scoop',
    '1 Heaping Scoop',
    '1.5 Scoops',
    '2 Level Scoops',
    '1 Tablet',
    '2 Tablets',
    '1 Softgel Tablet',
    '2 Softgel Tablets',
    '1 Capsule',
    '2 Capsules',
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
