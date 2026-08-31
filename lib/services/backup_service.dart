import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'hive_service.dart';

class BackupService {
  /// Export all Hive boxes into a JSON backup file
  static Future<File> exportBackup() async {
    final hive = HiveService();

    final Map<String, dynamic> backupData = {
      'app': 'MuscleMetric',
      'version': '1.0.0',
      'timestamp': DateTime.now().toIso8601String(),
      'preferences': hive.preferencesBox.toMap(),
      'workouts': hive.workoutsBox.toMap(),
      'exercises': hive.exercisesBox.toMap(),
      'prs': hive.prsBox.toMap(),
      'measurements': hive.measurementsBox.toMap(),
      'photos': hive.photosBox.toMap(),
      'supplements': hive.supplementsBox.toMap(),
      'supplementLogs': hive.supplementLogsBox.toMap(),
      'goals': hive.goalsBox.toMap(),
      'journal': hive.journalBox.toMap(),
      'imports': hive.importsBox.toMap(),
      'categories': hive.categoriesBox.toMap(),
    };

    final String jsonStr = jsonEncode(backupData);
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/muscle_metric_backup_${DateTime.now().millisecondsSinceEpoch}.json');
    await file.writeAsString(jsonStr);
    return file;
  }

  /// Validate backup JSON content
  static bool validateBackup(String jsonStr) {
    try {
      final Map<String, dynamic> data = jsonDecode(jsonStr);
      return data.containsKey('app') && data['app'] == 'MuscleMetric' && data.containsKey('workouts');
    } catch (e) {
      return false;
    }
  }

  /// Restore Hive boxes from a backup JSON string
  static Future<bool> restoreBackup(String jsonStr) async {
    if (!validateBackup(jsonStr)) return false;

    try {
      final Map<String, dynamic> data = jsonDecode(jsonStr);
      final hive = HiveService();

      await hive.clearAllData();

      if (data['preferences'] is Map) {
        await hive.preferencesBox.putAll(data['preferences']);
      }
      if (data['workouts'] is Map) {
        await hive.workoutsBox.putAll(data['workouts']);
      }
      if (data['exercises'] is Map) {
        await hive.exercisesBox.putAll(data['exercises']);
      }
      if (data['prs'] is Map) {
        await hive.prsBox.putAll(data['prs']);
      }
      if (data['measurements'] is Map) {
        await hive.measurementsBox.putAll(data['measurements']);
      }
      if (data['photos'] is Map) {
        await hive.photosBox.putAll(data['photos']);
      }
      if (data['supplements'] is Map) {
        await hive.supplementsBox.putAll(data['supplements']);
      }
      if (data['supplementLogs'] is Map) {
        await hive.supplementLogsBox.putAll(data['supplementLogs']);
      }
      if (data['goals'] is Map) {
        await hive.goalsBox.putAll(data['goals']);
      }
      if (data['journal'] is Map) {
        await hive.journalBox.putAll(data['journal']);
      }
      if (data['imports'] is Map) {
        await hive.importsBox.putAll(data['imports']);
      }
      if (data['categories'] is Map) {
        await hive.categoriesBox.putAll(data['categories']);
      }

      return true;
    } catch (e) {
      return false;
    }
  }
}
