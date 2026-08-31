import 'package:hive_flutter/hive_flutter.dart';
import '../core/constants/app_constants.dart';

class HiveService {
  static final HiveService _instance = HiveService._internal();
  factory HiveService() => _instance;
  HiveService._internal();

  late Box _preferencesBox;
  late Box _workoutsBox;
  late Box _exercisesBox;
  late Box _prsBox;
  late Box _measurementsBox;
  late Box _photosBox;
  late Box _supplementsBox;
  late Box _supplementLogsBox;
  late Box _goalsBox;
  late Box _journalBox;
  late Box _importsBox;
  late Box _categoriesBox;

  Box get preferencesBox => _preferencesBox;
  Box get workoutsBox => _workoutsBox;
  Box get exercisesBox => _exercisesBox;
  Box get prsBox => _prsBox;
  Box get measurementsBox => _measurementsBox;
  Box get photosBox => _photosBox;
  Box get supplementsBox => _supplementsBox;
  Box get supplementLogsBox => _supplementLogsBox;
  Box get goalsBox => _goalsBox;
  Box get journalBox => _journalBox;
  Box get importsBox => _importsBox;
  Box get categoriesBox => _categoriesBox;

  Future<void> init() async {
    await Hive.initFlutter();

    _preferencesBox = await Hive.openBox(AppConstants.boxPreferences);
    _workoutsBox = await Hive.openBox(AppConstants.boxWorkouts);
    _exercisesBox = await Hive.openBox(AppConstants.boxExercises);
    _prsBox = await Hive.openBox(AppConstants.boxPRs);
    _measurementsBox = await Hive.openBox(AppConstants.boxMeasurements);
    _photosBox = await Hive.openBox(AppConstants.boxPhotos);
    _supplementsBox = await Hive.openBox(AppConstants.boxSupplements);
    _supplementLogsBox = await Hive.openBox(AppConstants.boxSupplementLogs);
    _goalsBox = await Hive.openBox(AppConstants.boxGoals);
    _journalBox = await Hive.openBox(AppConstants.boxJournal);
    _importsBox = await Hive.openBox(AppConstants.boxImports);
    _categoriesBox = await Hive.openBox(AppConstants.boxCategories);
  }

  // Helper clear functions for Data Management
  Future<void> clearWorkouts() async => await _workoutsBox.clear();
  Future<void> clearMeasurements() async => await _measurementsBox.clear();
  Future<void> clearSupplements() async {
    await _supplementsBox.clear();
    await _supplementLogsBox.clear();
  }
  Future<void> clearAllData() async {
    await _preferencesBox.clear();
    await _workoutsBox.clear();
    await _exercisesBox.clear();
    await _prsBox.clear();
    await _measurementsBox.clear();
    await _photosBox.clear();
    await _supplementsBox.clear();
    await _supplementLogsBox.clear();
    await _goalsBox.clear();
    await _journalBox.clear();
    await _importsBox.clear();
    await _categoriesBox.clear();
  }
}
